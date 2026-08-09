from typing import TypedDict

from langgraph.graph import END, StateGraph

from ..schemas import AgentPlan, AgentReview, CreativeResult
from ..services.ai_provider import AIProvider


class AgentState(TypedDict, total=False):
    goal: str
    requested_outputs: list[int]
    reference_image_url: str
    knowledge_context: str
    knowledge_sources: list[str]
    plan: AgentPlan
    result: CreativeResult
    review: AgentReview


def review_result(result: CreativeResult, outputs: list[int]) -> AgentReview:
    issues: list[str] = []
    if not result.title.strip():
        issues.append("缺少明确项目标题")
    if not result.slogan.strip():
        issues.append("缺少品牌口号")
    if 0 in outputs and len(result.body.strip()) < 80:
        issues.append("文案正文信息量不足")
    if 1 in outputs and not result.posterDescription.strip():
        issues.append("缺少可执行的视觉提示词")
    if 2 in outputs and len(result.slides) < 5:
        issues.append("PPT结构少于5页")
    if 3 in outputs and not result.videoScript.strip():
        issues.append("缺少分秒视频脚本")
    score = max(0, 100 - len(issues) * 18)
    return AgentReview(
        passed=not issues,
        score=score,
        issues=issues,
        summary="内容结构完整，可以进入作品交付。" if not issues else "存在需要补充的内容：" + "；".join(issues),
    )


def build_agent_graph(provider: AIProvider):
    async def planner(state: AgentState) -> AgentState:
        if state.get("plan") is not None:
            return {}
        plan = await provider.plan(
            state["goal"],
            state.get("requested_outputs", []),
            state.get("knowledge_context", ""),
            state.get("knowledge_sources", []),
        )
        return {"plan": plan}

    async def executor(state: AgentState) -> AgentState:
        plan = state["plan"]
        step_text = "\n".join(
            f"{step.id}. {step.agent}使用{step.tool}：{step.objective}"
            for step in plan.steps
        )
        knowledge = state.get("knowledge_context", "")
        prompt = (
            f"用户目标：{plan.goal}\n"
            f"目标受众：{plan.audience}\n"
            f"创作策略：{plan.strategy}\n"
            f"智能体执行计划：\n{step_text}\n"
            "所有产出必须共享同一项目事实、受众、核心卖点、视觉方向和行动号召。"
        )
        if knowledge:
            prompt += f"\n可参考知识库：\n{knowledge[:8000]}"
        result = await provider.create(
            prompt,
            plan.outputs,
            state.get("reference_image_url", ""),
        )
        return {"result": result}

    async def reviewer(state: AgentState) -> AgentState:
        return {"review": review_result(state["result"], state["plan"].outputs)}

    graph = StateGraph(AgentState)
    graph.add_node("planner", planner)
    graph.add_node("tool_executor", executor)
    graph.add_node("quality_reviewer", reviewer)
    graph.set_entry_point("planner")
    graph.add_edge("planner", "tool_executor")
    graph.add_edge("tool_executor", "quality_reviewer")
    graph.add_edge("quality_reviewer", END)
    return graph.compile()
