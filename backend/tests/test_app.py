import os
from pathlib import Path
from io import BytesIO
from unittest.mock import AsyncMock

os.environ["DATABASE_URL"] = "sqlite:///./data/test_ai_studio.db"
os.environ["AI_API_KEY"] = ""
os.environ["DEEPSEEK_API_KEY"] = ""
os.environ["VOLCENGINE_API_KEY"] = ""

from fastapi.testclient import TestClient
from openpyxl import Workbook
from openpyxl.chart import BarChart, Reference
from PIL import Image

from app.main import app
from app.database import SessionLocal
from app.models import Conversation
from app.services.ai_provider import requested_video_duration, requested_video_ratio
from app.services.document_service import extract_document


def test_health() -> None:
    with TestClient(app) as client:
        response = client.get("/health")
        assert response.status_code == 200
        body = response.json()
        assert body["ok"] is True
        assert body["langGraph"] is True
        assert body["textProvider"] == "deepseek"
        assert body["imageProvider"] == "volcengine"
        api_response = client.get("/api/health")
        assert api_response.status_code == 200
        assert api_response.json()["ok"] is True


def test_web_workspace() -> None:
    with TestClient(app) as client:
        response = client.get("/web/")
        assert response.status_code == 200
        assert "AI鸿蒙创意工坊" in response.text
        assert "一键打通四个真实流程" in response.text
        script = client.get("/web/app.js")
        assert script.status_code == 200
        assert "linkedPrompt" in script.text
        assert "runPipeline" in script.text
        assert "runDemo" in script.text


def test_work_can_be_saved_and_deleted() -> None:
    with TestClient(app) as client:
        saved = client.post(
            "/api/works",
            json={
                "creation_type": "文案",
                "title": "网页端流程测试",
                "prompt": "测试主题",
                "content": {"body": "测试内容"},
                "content_url": "",
            },
        )
        assert saved.status_code == 200
        work_id = saved.json()["id"]
        deleted = client.delete(f"/api/works/{work_id}")
        assert deleted.status_code == 200
        assert deleted.json() == {"deleted": True, "id": work_id}


def test_video_options() -> None:
    assert requested_video_duration("生成6秒竖屏视频") == 6
    assert requested_video_duration("生成60秒四窗口演示") == 60
    assert requested_video_duration("生成30秒视频") == 5
    assert requested_video_ratio("生成6秒9:16视频") == "9:16"


def test_offline_chat() -> None:
    with TestClient(app) as client:
        knowledge = client.post(
            "/api/knowledge",
            json={"title": "星火课堂资料", "content": "星火课堂面向高校学生提供AI创作课程。"},
        )
        assert knowledge.status_code == 200
        response = client.post("/api/chat", json={"message": "帮我制定学习计划"})
        assert response.status_code == 200
        assert response.json()["answer"]
        follow_up = client.post(
            "/api/chat",
            json={
                "message": "继续补充执行步骤",
                "conversation_id": response.json()["conversationId"],
            },
        )
        assert follow_up.status_code == 200
        assert follow_up.json()["conversationId"] != response.json()["conversationId"]
        third = client.post(
            "/api/chat",
            json={
                "message": "再补充验收标准",
                "conversation_id": follow_up.json()["conversationId"],
            },
        )
        assert third.status_code == 200
        history = client.get(f"/api/conversations/{third.json()['conversationId']}")
        assert history.status_code == 200
        assert len(history.json()["messages"]) == 6
        conversations = client.get("/api/conversations")
        assert conversations.status_code == 200
        assert any(
            item["id"] == third.json()["conversationId"]
            for item in conversations.json()
        )
        with SessionLocal() as db:
            third_row = db.get(Conversation, third.json()["conversationId"])
            second_row = db.get(Conversation, follow_up.json()["conversationId"])
            assert third_row is not None and third_row.parent_id == second_row.id
            assert second_row is not None and second_row.parent_id == response.json()["conversationId"]
        rag_response = client.post("/api/chat", json={"message": "星火课堂面向谁？"})
        assert rag_response.status_code == 200
        assert "星火课堂资料" in rag_response.json()["sources"]


def test_create_text_and_ppt() -> None:
    with TestClient(app) as client:
        response = client.post(
            "/api/create",
            json={"prompt": "生成10页校园创新项目路演PPT", "outputs": [0, 2]},
        )
        assert response.status_code == 200
        result = response.json()["result"]
        assert len(result["slides"]) == 10
        assert result["pptUrl"].endswith(".pptx")
        assert Path("generated", Path(result["pptUrl"]).name).exists()


def test_agent_plans_executes_reviews_and_saves_outputs() -> None:
    with TestClient(app) as client:
        plan_response = client.post(
            "/api/agent/plan",
            json={
                "goal": "为校园AI创意节生成文案和5页PPT",
                "requested_outputs": [0, 2],
                "use_knowledge": False,
            },
        )
        assert plan_response.status_code == 200
        plan = plan_response.json()["plan"]
        assert plan["outputs"] == [0, 2]
        assert len(plan["steps"]) >= 4
        assert plan["steps"][0]["agent"] == "规划Agent"

        run_response = client.post(
            "/api/agent/run",
            json={
                "goal": "为校园AI创意节生成文案和5页PPT",
                "requested_outputs": [0, 2],
                "use_knowledge": False,
                "plan": plan,
                "save_outputs": True,
            },
        )
        assert run_response.status_code == 200
        payload = run_response.json()
        assert payload["runId"] > 0
        assert payload["review"]["score"] >= 80
        assert payload["result"]["pptUrl"].endswith(".pptx")
        runs = client.get("/api/agent/runs")
        assert runs.status_code == 200
        assert any(item["id"] == payload["runId"] for item in runs.json())


def test_upload_excel_to_knowledge() -> None:
    workbook = Workbook()
    sheet = workbook.active
    sheet.append(["产品", "销量"])
    sheet.append(["AI课程", 120])
    payload = BytesIO()
    workbook.save(payload)
    with TestClient(app) as client:
        response = client.post(
            "/api/knowledge/upload",
            files={
                "file": (
                    "sales.xlsx",
                    payload.getvalue(),
                    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                )
            },
        )
        assert response.status_code == 200
        assert response.json()["title"] == "sales.xlsx"
        deleted = client.delete(f"/api/knowledge/{response.json()['id']}")
        assert deleted.status_code == 200
        assert deleted.json()["deleted"] is True


def test_excel_formula_and_chart_summary() -> None:
    workbook = Workbook()
    sheet = workbook.active
    sheet.title = "经营数据"
    sheet.append(["月份", "收入"])
    sheet.append(["一月", 100])
    sheet.append(["二月", 150])
    sheet["B4"] = "=SUM(B2:B3)"
    chart = BarChart()
    chart.title = "月度收入"
    chart.add_data(Reference(sheet, min_col=2, min_row=1, max_row=3), titles_from_data=True)
    sheet.add_chart(chart, "D2")
    payload = BytesIO()
    workbook.save(payload)

    content = extract_document("analysis.xlsx", payload.getvalue())
    assert "[公式：=SUM(B2:B3)]" in content
    assert "图表摘要" in content
    assert "柱状图" in content
    assert "月度收入" in content


def test_upload_legacy_excel_to_knowledge(monkeypatch) -> None:
    class FakeSheet:
        nrows = 2
        ncols = 2
        values = [["产品", "销量"], ["AI课程", 88]]

        def cell_value(self, row_index: int, column_index: int):
            return self.values[row_index][column_index]

    class FakeWorkbook:
        def sheet_names(self) -> list[str]:
            return ["旧版销售表"]

        def sheet_by_name(self, _sheet_name: str) -> FakeSheet:
            return FakeSheet()

        def release_resources(self) -> None:
            pass

    monkeypatch.setattr(
        "app.services.document_service.xlrd.open_workbook",
        lambda file_contents, on_demand: FakeWorkbook(),
    )
    with TestClient(app) as client:
        response = client.post(
            "/api/knowledge/upload",
            files={"file": ("legacy.xls", b"legacy-xls", "application/vnd.ms-excel")},
        )
        assert response.status_code == 200
        assert response.json()["title"] == "legacy.xls"
        deleted = client.delete(f"/api/knowledge/{response.json()['id']}")
        assert deleted.status_code == 200


def test_scanned_pdf_uses_ocr(monkeypatch) -> None:
    image = Image.new("RGB", (300, 180), "white")
    payload = BytesIO()
    image.save(payload, format="PDF")
    monkeypatch.setattr("app.main.render_pdf_pages", lambda data, path: [b"fake-png"])
    ocr_mock = AsyncMock(return_value="扫描件识别文字")
    monkeypatch.setattr("app.main.provider.ocr_images", ocr_mock)
    with TestClient(app) as client:
        response = client.post(
            "/api/knowledge/upload",
            files={"file": ("scan.pdf", payload.getvalue(), "application/pdf")},
        )
        assert response.status_code == 200
        assert response.json()["title"] == "scan.pdf"
        ocr_mock.assert_awaited_once()
