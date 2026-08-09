from typing import TypedDict

from langgraph.graph import END, StateGraph

from ..schemas import CreativeResult
from ..services.ai_provider import AIProvider


class CreativeState(TypedDict, total=False):
    prompt: str
    outputs: list[int]
    reference_image_url: str
    result: CreativeResult


def build_creative_graph(provider: AIProvider):
    async def create_content(state: CreativeState) -> CreativeState:
        result = await provider.create(
            state["prompt"],
            state.get("outputs", [0, 1, 2, 3]),
            state.get("reference_image_url", ""),
        )
        return {"result": result}

    graph = StateGraph(CreativeState)
    graph.add_node("creative_agent", create_content)
    graph.set_entry_point("creative_agent")
    graph.add_edge("creative_agent", END)
    return graph.compile()
