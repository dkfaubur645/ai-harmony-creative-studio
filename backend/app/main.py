import json
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import Depends, FastAPI, File, HTTPException, Query, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles
from sqlalchemy import inspect, select, text
from sqlalchemy.orm import Session

from .agents.agent_graph import build_agent_graph
from .agents.creative_graph import build_creative_graph
from .config import get_settings
from .database import Base, engine, get_db
from .models import AgentRun, Conversation, Creation, KnowledgeDocument
from .schemas import (
    AgentPlanRequest,
    AgentRunRequest,
    ChatRequest,
    CreateRequest,
    CreativeResult,
    KnowledgeCreate,
    PPTConversationRequest,
    WorkCreate,
)
from .services.ai_provider import AIProvider
from .services.ppt_service import create_pptx
from .services.rag_service import retrieve
from .services.document_service import ScannedPdfError, extract_document, render_pdf_pages


settings = get_settings()
provider = AIProvider(settings)
creative_graph = build_creative_graph(provider)
agent_graph = build_agent_graph(provider)
web_dir = Path(__file__).resolve().parents[2] / "web"


def conversation_chain(db: Session, conversation_id: int, limit: int = 8) -> list[Conversation]:
    chain: list[Conversation] = []
    current = db.get(Conversation, conversation_id)
    while current is not None and len(chain) < limit:
        chain.append(current)
        current = db.get(Conversation, current.parent_id) if current.parent_id else None
    return list(reversed(chain))


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(bind=engine)
    columns = {column["name"] for column in inspect(engine).get_columns("conversations")}
    if "parent_id" not in columns:
        with engine.begin() as connection:
            connection.execute(text("ALTER TABLE conversations ADD COLUMN parent_id INTEGER"))
    yield


app = FastAPI(
    title="AI鸿蒙创意工坊 API",
    version="1.0.0",
    lifespan=lifespan,
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/api/health")
@app.get("/health")
def health() -> dict[str, object]:
    return {
        "ok": True,
        "configured": settings.configured,
        "provider": "deepseek+volcengine",
        "textProvider": "deepseek",
        "model": settings.ai_text_model,
        "imageProvider": "volcengine",
        "videoProvider": "volcengine",
        "imageConfigured": settings.media_configured,
        "videoConfigured": settings.media_configured,
        "database": "postgresql" if settings.database_url.startswith("postgresql") else "sqlite",
        "langGraph": True,
    }


@app.post("/api/create")
async def create(request: CreateRequest) -> dict[str, object]:
    try:
        state = await creative_graph.ainvoke({
            "prompt": request.prompt,
            "outputs": request.outputs,
            "reference_image_url": request.referenceImageUrl,
        })
        result: CreativeResult = state["result"]
        if 2 in request.outputs:
            ppt_path = create_pptx(result, settings.generated_dir)
            result.pptUrl = f"/files/{ppt_path.name}"
        return {"model": settings.ai_text_model if settings.configured else "offline-demo", "result": result}
    except Exception as error:
        raise HTTPException(status_code=502, detail=f"生成失败：{error}") from error


def knowledge_for_goal(
    db: Session,
    goal: str,
    enabled: bool,
) -> tuple[str, list[str]]:
    if not enabled:
        return "", []
    documents = retrieve(db, goal)
    context = "\n\n".join(
        f"文档：{document.title}\n{document.content[:4000]}"
        for document in documents
    )
    return context, [document.title for document in documents]


@app.post("/api/agent/plan")
async def plan_agent(
    request: AgentPlanRequest,
    db: Session = Depends(get_db),
) -> dict[str, object]:
    try:
        context, sources = knowledge_for_goal(db, request.goal, request.use_knowledge)
        plan = await provider.plan(
            request.goal,
            request.requested_outputs,
            context,
            sources,
        )
        return {"plan": plan}
    except Exception as error:
        raise HTTPException(status_code=502, detail=f"智能体规划失败：{error}") from error


@app.post("/api/agent/run")
async def run_agent(
    request: AgentRunRequest,
    db: Session = Depends(get_db),
) -> dict[str, object]:
    try:
        context, sources = knowledge_for_goal(db, request.goal, request.use_knowledge)
        initial_state: dict[str, object] = {
            "goal": request.goal,
            "requested_outputs": request.requested_outputs,
            "reference_image_url": request.referenceImageUrl,
            "knowledge_context": context,
            "knowledge_sources": sources,
        }
        if request.plan is not None:
            initial_state["plan"] = request.plan
        state = await agent_graph.ainvoke(initial_state)
        plan = state["plan"]
        result: CreativeResult = state["result"]
        review = state["review"]
        if 2 in plan.outputs:
            ppt_path = create_pptx(result, settings.generated_dir)
            result.pptUrl = f"/files/{ppt_path.name}"
        status = "waiting_video" if result.videoTaskId and not result.videoUrl else "completed"
        run = AgentRun(
            goal=request.goal,
            status=status,
            plan_json=plan.model_dump_json(),
            result_json=result.model_dump_json(),
            review_json=review.model_dump_json(),
        )
        db.add(run)
        if request.save_outputs:
            names = {
                0: "文案",
                1: "图片",
                2: "PPT",
                3: "视频",
                4: "对话需求",
                5: "语音脚本",
                6: "音乐方案",
                7: "数据分析",
                8: "PDF处理",
                9: "Excel处理",
                10: "思维导图",
                11: "知识库RAG",
            }
            urls = {0: "", 1: result.posterUrl, 2: result.pptUrl, 3: result.videoUrl}
            content = result.model_dump()
            for output in plan.outputs:
                db.add(Creation(
                    creation_type=names.get(output, "Agent任务"),
                    title=result.title,
                    prompt=request.goal,
                    content_json=json.dumps(content, ensure_ascii=False),
                    content_url=urls.get(output, ""),
                ))
        db.commit()
        db.refresh(run)
        return {
            "runId": run.id,
            "status": status,
            "model": settings.ai_text_model if settings.configured else "offline-agent",
            "plan": plan,
            "review": review,
            "result": result,
        }
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=502, detail=f"智能体执行失败：{error}") from error


@app.get("/api/agent/runs")
def list_agent_runs(db: Session = Depends(get_db)) -> list[dict[str, object]]:
    rows = db.scalars(
        select(AgentRun).order_by(AgentRun.created_at.desc()).limit(30)
    ).all()
    return [
        {
            "id": row.id,
            "goal": row.goal,
            "status": row.status,
            "plan": json.loads(row.plan_json),
            "review": json.loads(row.review_json),
            "createdAt": row.created_at.isoformat(),
        }
        for row in rows
    ]


@app.post("/api/chat")
async def chat(request: ChatRequest, db: Session = Depends(get_db)) -> dict[str, object]:
    try:
        history: list[dict[str, str]] = []
        if request.conversation_id is not None:
            for previous in conversation_chain(db, request.conversation_id):
                history.extend([
                    {"role": "user", "content": previous.message},
                    {"role": "assistant", "content": previous.response},
                ])
        sources: list[str] = []
        if request.use_knowledge:
            documents = retrieve(db, request.message)
            if documents:
                context = "\n\n".join(
                    f"文档：{document.title}\n{document.content[:4000]}"
                    for document in documents
                )
                history.insert(0, {
                    "role": "system",
                    "content": "请优先依据以下知识库内容回答；资料不足时明确说明。\n\n" + context,
                })
                sources = [document.title for document in documents]
        answer = await provider.chat(request.message, history)
        row = Conversation(
            message=request.message,
            response=answer,
            parent_id=request.conversation_id,
        )
        db.add(row)
        db.commit()
        db.refresh(row)
        return {"conversationId": row.id, "answer": answer, "sources": sources}
    except Exception as error:
        db.rollback()
        raise HTTPException(status_code=502, detail=f"对话失败：{error}") from error


@app.get("/api/conversations")
def list_conversations(db: Session = Depends(get_db)) -> list[dict[str, object]]:
    rows = db.scalars(
        select(Conversation).order_by(Conversation.created_at.desc()).limit(200)
    ).all()
    parent_ids = {row.parent_id for row in rows if row.parent_id is not None}
    leaves = [row for row in rows if row.id not in parent_ids][:50]
    result: list[dict[str, object]] = []
    for leaf in leaves:
        chain = conversation_chain(db, leaf.id)
        first = chain[0] if chain else leaf
        result.append({
            "id": leaf.id,
            "title": first.message[:36],
            "preview": leaf.response[:100],
            "messageCount": len(chain) * 2,
            "updatedAt": leaf.created_at.isoformat(),
        })
    return result


@app.get("/api/conversations/{conversation_id}")
def get_conversation(conversation_id: int, db: Session = Depends(get_db)) -> dict[str, object]:
    chain = conversation_chain(db, conversation_id)
    if not chain:
        raise HTTPException(status_code=404, detail="对话不存在")
    messages: list[dict[str, str]] = []
    for row in chain:
        messages.extend([
            {"role": "user", "content": row.message},
            {"role": "assistant", "content": row.response},
        ])
    return {"conversationId": conversation_id, "messages": messages}


@app.post("/api/ppt/chat")
async def ppt_chat(request: PPTConversationRequest) -> dict[str, object]:
    user_messages = [item.content for item in request.messages if item.role == "user"]
    joined = "；".join(user_messages)
    if len(user_messages) < 2:
        return {"reply": "这份PPT主要用于什么场景，面向哪些观众？", "ready": False}
    if "页" not in joined:
        return {"reply": "你希望生成多少页？建议选择10、12或15页。", "ready": False}
    if len(user_messages) < 4:
        return {"reply": "最后请选择视觉风格：科技、商务、教育或发布会风。", "ready": False}
    return {
        "reply": f"需求已确认：{joined}。可以开始生成PPT。",
        "ready": True,
    }


@app.post("/api/ppt/generate")
async def ppt_generate(request: PPTConversationRequest) -> dict[str, object]:
    conversation = "\n".join(
        f"{'AI' if item.role == 'assistant' else '用户'}：{item.content}"
        for item in request.messages
    )
    create_request = CreateRequest(prompt=f"根据以下对话生成PPT：\n{conversation}", outputs=[2])
    return await create(create_request)


@app.get("/api/video/status")
async def video_status(id: str = Query(min_length=1)) -> dict[str, str]:
    try:
        return await provider.video_status(id)
    except Exception as error:
        message = str(error).strip() or error.__class__.__name__
        raise HTTPException(status_code=502, detail=f"视频状态查询失败：{message}") from error


@app.get("/files/{file_name}")
def files(file_name: str) -> FileResponse:
    safe_name = Path(file_name).name
    file_path = settings.generated_dir / safe_name
    allowed_suffixes = {".pptx", ".png", ".jpg", ".jpeg", ".mp4"}
    if file_path.suffix.lower() not in allowed_suffixes or not file_path.exists():
        raise HTTPException(status_code=404, detail="文件不存在")
    return FileResponse(file_path)


@app.post("/api/works")
def save_work(work: WorkCreate, db: Session = Depends(get_db)) -> dict[str, object]:
    row = Creation(
        creation_type=work.creation_type,
        title=work.title,
        prompt=work.prompt,
        content_json=json.dumps(work.content, ensure_ascii=False),
        content_url=work.content_url,
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return {"id": row.id, "createdAt": row.created_at.isoformat()}


@app.post("/api/knowledge")
def add_knowledge(document: KnowledgeCreate, db: Session = Depends(get_db)) -> dict[str, object]:
    row = KnowledgeDocument(title=document.title, content=document.content)
    db.add(row)
    db.commit()
    db.refresh(row)
    return {"id": row.id, "title": row.title, "createdAt": row.created_at.isoformat()}


@app.get("/api/knowledge")
def list_knowledge(db: Session = Depends(get_db)) -> list[dict[str, object]]:
    rows = db.scalars(
        select(KnowledgeDocument).order_by(KnowledgeDocument.created_at.desc()).limit(100)
    ).all()
    return [
        {
            "id": row.id,
            "title": row.title,
            "preview": row.content[:120],
            "createdAt": row.created_at.isoformat(),
        }
        for row in rows
    ]


@app.delete("/api/knowledge/{document_id}")
def delete_knowledge(document_id: int, db: Session = Depends(get_db)) -> dict[str, object]:
    row = db.get(KnowledgeDocument, document_id)
    if row is None:
        raise HTTPException(status_code=404, detail="知识资料不存在")
    db.delete(row)
    db.commit()
    return {"deleted": True, "id": document_id}


@app.post("/api/knowledge/upload")
async def upload_knowledge(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
) -> dict[str, object]:
    file_name = Path(file.filename or "document").name
    try:
        data = await file.read()
        try:
            content = extract_document(file_name, data)
        except ScannedPdfError:
            images = render_pdf_pages(data, settings.pdftoppm_path)
            content = await provider.ocr_images(images)
        row = KnowledgeDocument(title=file_name, content=content)
        db.add(row)
        db.commit()
        db.refresh(row)
        return {
            "id": row.id,
            "title": row.title,
            "preview": row.content[:120],
            "createdAt": row.created_at.isoformat(),
        }
    except ValueError as error:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(error)) from error
    finally:
        await file.close()


@app.get("/api/works")
def list_works(db: Session = Depends(get_db)) -> list[dict[str, object]]:
    rows = db.scalars(select(Creation).order_by(Creation.created_at.desc()).limit(100)).all()
    return [
        {
            "id": row.id,
            "type": row.creation_type,
            "title": row.title,
            "prompt": row.prompt,
            "content": json.loads(row.content_json),
            "url": row.content_url,
            "createdAt": row.created_at.isoformat(),
        }
        for row in rows
    ]


@app.delete("/api/works/{work_id}")
def delete_work(work_id: int, db: Session = Depends(get_db)) -> dict[str, object]:
    row = db.get(Creation, work_id)
    if row is None:
        raise HTTPException(status_code=404, detail="作品不存在")
    db.delete(row)
    db.commit()
    return {"deleted": True, "id": work_id}


if web_dir.exists():
    app.mount("/web", StaticFiles(directory=web_dir, html=True), name="web")
