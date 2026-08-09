from typing import Any, Literal

from pydantic import BaseModel, Field


class Slide(BaseModel):
    index: int
    title: str
    summary: str
    imageUrl: str = ""


class CreativeResult(BaseModel):
    title: str
    slogan: str
    body: str
    posterDescription: str
    videoScript: str
    slides: list[Slide]
    pptUrl: str = ""
    posterUrl: str = ""
    videoTaskId: str = ""
    videoStatus: str = ""
    videoUrl: str = ""


class CreateRequest(BaseModel):
    prompt: str = Field(min_length=1, max_length=500)
    outputs: list[int] = Field(default_factory=lambda: [0, 1, 2, 3])
    referenceImageUrl: str = Field(default="", max_length=2000)


class AgentPlanStep(BaseModel):
    id: int
    name: str
    agent: str
    tool: str
    objective: str
    dependsOn: list[int] = Field(default_factory=list)


class AgentPlan(BaseModel):
    goal: str
    audience: str
    strategy: str
    outputs: list[int]
    steps: list[AgentPlanStep]
    knowledgeSources: list[str] = Field(default_factory=list)


class AgentPlanRequest(BaseModel):
    goal: str = Field(min_length=3, max_length=1000)
    requested_outputs: list[int] = Field(default_factory=list)
    use_knowledge: bool = True


class AgentRunRequest(AgentPlanRequest):
    referenceImageUrl: str = Field(default="", max_length=2000)
    plan: AgentPlan | None = None
    save_outputs: bool = True


class AgentReview(BaseModel):
    passed: bool
    score: int = Field(ge=0, le=100)
    issues: list[str] = Field(default_factory=list)
    summary: str


class ChatMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=2000)


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=4000)
    conversation_id: int | None = None
    use_knowledge: bool = True


class KnowledgeCreate(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    content: str = Field(min_length=1, max_length=100_000)


class PPTConversationRequest(BaseModel):
    messages: list[ChatMessage]


class WorkCreate(BaseModel):
    creation_type: str
    title: str
    prompt: str
    content: dict[str, Any]
    content_url: str = ""
