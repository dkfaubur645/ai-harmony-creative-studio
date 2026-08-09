export interface AgentStep {
  id: number;
  title: string;
  description: string;
}

export interface AgentPlanStep {
  id: number;
  name: string;
  agent: string;
  tool: string;
  objective: string;
  dependsOn: number[];
}

export interface AgentPlan {
  goal: string;
  audience: string;
  strategy: string;
  outputs: number[];
  steps: AgentPlanStep[];
  knowledgeSources: string[];
}

export interface AgentReview {
  passed: boolean;
  score: number;
  issues: string[];
  summary: string;
}

export interface PPTSlide {
  index: number;
  title: string;
  summary: string;
  imageUrl?: string;
}

export interface CreativeResult {
  title: string;
  slogan: string;
  body: string;
  posterDescription: string;
  videoScript: string;
  slides: PPTSlide[];
  pptUrl?: string;
  posterUrl?: string;
  videoTaskId?: string;
  videoStatus?: string;
  videoUrl?: string;
}

export interface WorkItem {
  id: string;
  title: string;
  type: string;
  date: string;
  status: string;
  prompt: string;
  result: CreativeResult;
  outputTypes?: number[];
  coverKey?: string;
}
