import { http } from '@kit.NetworkKit';
import { ApiConfig } from '../common/ApiConfig';
import { AgentPlan, AgentPlanStep, AgentReview, AgentStep, CreativeResult } from '../model/WorkModel';
import { AGENT_STEPS } from './DemoData';

export interface CreativeTask {
  prompt: string;
  steps: AgentStep[];
  result: CreativeResult;
  source: string;
}

export interface AgentTask extends CreativeTask {
  runId: number;
  plan: AgentPlan;
  review: AgentReview;
}

export interface AIConnectionStatus {
  online: boolean;
  label: string;
}

export interface AIService {
  createTask(prompt: string, outputs?: number[], referenceImageUrl?: string): Promise<CreativeTask>;
  runAgent(prompt: string, outputs?: number[], useKnowledge?: boolean): Promise<AgentTask>;
}

interface CreativeApiResponse {
  result: CreativeResult;
  model: string;
}

interface CreativeApiRequest {
  prompt: string;
  outputs: number[];
  referenceImageUrl: string;
}

interface AgentApiResponse {
  runId: number;
  status: string;
  model: string;
  plan: AgentPlan;
  review: AgentReview;
  result: CreativeResult;
}

export interface VideoTaskStatus {
  status: string;
  videoUrl: string;
}

export interface ChatReply {
  conversationId: number;
  answer: string;
  sources?: string[];
}

export class DeepSeekAIService implements AIService {
  async runAgent(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    useKnowledge: boolean = true
  ): Promise<AgentTask> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/agent/run',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            goal: prompt,
            requested_outputs: outputs,
            use_knowledge: useKnowledge,
            referenceImageUrl: '',
            save_outputs: false
          }),
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('智能体服务暂时不可用');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      const payload: AgentApiResponse = JSON.parse(raw) as AgentApiResponse;
      const steps: AgentStep[] = payload.plan.steps.map((item: AgentPlanStep) => {
        const step: AgentStep = {
          id: item.id,
          title: item.name,
          description: item.agent + ' · ' + item.tool + ' · ' + item.objective
        };
        return step;
      });
      return {
        runId: payload.runId,
        prompt: prompt,
        steps: steps,
        result: payload.result,
        source: 'LangGraph · ' + payload.model + ' · 质量分 ' + payload.review.score.toString(),
        plan: payload.plan,
        review: payload.review
      };
    } finally {
      request.destroy();
    }
  }

  async chat(message: string, conversationId: number = 0, useKnowledge: boolean = true): Promise<ChatReply> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/chat',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({
            message: message,
            conversation_id: conversationId > 0 ? conversationId : null,
            use_knowledge: useKnowledge
          }),
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('对话服务暂时不可用');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as ChatReply;
    } finally {
      request.destroy();
    }
  }

  async checkStatus(): Promise<AIConnectionStatus> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(ApiConfig.HEALTH_URL, {
        method: http.RequestMethod.GET,
        connectTimeout: 2000,
        readTimeout: 3000
      });
      if (response.responseCode !== 200) {
        return { online: false, label: '离线模式' };
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      const payload: Record<string, boolean | string> = JSON.parse(raw) as Record<string, boolean | string>;
      return payload['configured'] === true
        ? { online: true, label: 'AI 模型已连接' }
        : { online: false, label: '代理未配置' };
    } catch (error) {
      return { online: false, label: '离线模式' };
    } finally {
      request.destroy();
    }
  }

  async createTask(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    referenceImageUrl: string = ''
  ): Promise<CreativeTask> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const body: CreativeApiRequest = {
        prompt: prompt,
        outputs: outputs,
        referenceImageUrl: referenceImageUrl
      };
      const response: http.HttpResponse = await request.request(ApiConfig.CREATIVE_API_URL, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json'
        },
        extraData: JSON.stringify(body),
        connectTimeout: ApiConfig.CONNECT_TIMEOUT,
        readTimeout: ApiConfig.READ_TIMEOUT
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('AI 服务暂时不可用（' + response.responseCode.toString() + '）');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      const payload: CreativeApiResponse = JSON.parse(raw) as CreativeApiResponse;
      if (!payload.result || !payload.result.title || !payload.result.slides || !payload.result.videoScript) {
        throw new Error('AI 服务返回内容不完整');
      }
      return {
        prompt: prompt,
        steps: AGENT_STEPS,
        result: payload.result,
        source: payload.model
      };
    } finally {
      request.destroy();
    }
  }

  async queryVideoStatus(taskId: string): Promise<VideoTaskStatus> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const url: string = ApiConfig.API_BASE_URL +
        '/api/video/status?id=' + encodeURIComponent(taskId);
      const response: http.HttpResponse = await request.request(url, {
        method: http.RequestMethod.GET,
        connectTimeout: ApiConfig.CONNECT_TIMEOUT,
        readTimeout: 30000
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('视频状态查询失败');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as VideoTaskStatus;
    } finally {
      request.destroy();
    }
  }
}

export class MockAIService implements AIService {
  async runAgent(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    useKnowledge: boolean = true
  ): Promise<AgentTask> {
    const normalizedOutputs: number[] = outputs.length > 0 ? outputs : this.inferOutputs(prompt);
    const task: CreativeTask = await this.createTask(prompt, normalizedOutputs);
    const plan: AgentPlan = {
      goal: prompt,
      audience: '学生、教师、创业团队和小微企业',
      strategy: '共享上下文完成内容创作，并在交付前进行一致性检查。',
      outputs: normalizedOutputs,
      steps: AGENT_STEPS.map((item: AgentStep) => {
        const step: AgentPlanStep = {
          id: item.id,
          name: item.title,
          agent: item.id === 1 ? '规划Agent' : '创作Agent',
          tool: item.description,
          objective: item.description,
          dependsOn: item.id > 1 ? [item.id - 1] : []
        };
        return step;
      }),
      knowledgeSources: []
    };
    return {
      runId: 0,
      prompt: task.prompt,
      steps: task.steps,
      result: task.result,
      source: '离线规则Agent',
      plan: plan,
      review: {
        passed: true,
        score: 88,
        issues: [],
        summary: '离线内容结构检查通过'
      }
    };
  }

  async createTask(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    referenceImageUrl: string = ''
  ): Promise<CreativeTask> {
    const keyword: string = this.getProjectKeyword(prompt);
    const result: CreativeResult = {
      title: keyword,
      slogan: '让灵感被看见，让创意即刻发生',
      body: '围绕“' + keyword + '”，AI 创作智能体已完成需求理解、受众分析、核心卖点提炼与传播表达设计，形成可继续生成图片、PPT和视频的创意方案。',
      posterDescription: '采用深空蓝与鸿蒙紫为主色，中心主体配合流动光轨，呈现科技、连接与未来感；画面预留标题、口号和行动按钮区域。',
      videoScript: '0—5秒：主视觉由光点聚合；5—15秒：展示核心产品与创作能力；15—25秒：文案、海报、PPT和视频结果依次出现；25—30秒：呈现品牌口号与行动号召。',
      slides: [
        { index: 1, title: '项目愿景', summary: keyword + '：一句话定义创意方向' },
        { index: 2, title: '需求洞察', summary: '目标用户、真实痛点与使用场景' },
        { index: 3, title: '解决方案', summary: 'AI 智能体协同完成文案、视觉与演示' },
        { index: 4, title: '技术架构', summary: 'HarmonyOS NEXT、ArkTS、ArkUI 与服务分层' },
        { index: 5, title: '核心优势', summary: '端侧体验、多设备适配与结构化创作' },
        { index: 6, title: '商业价值', summary: '降低创作门槛，提高内容生产效率' },
        { index: 7, title: '应用场景', summary: '校园创新、企业路演与全民创作' },
        { index: 8, title: '产品演示', summary: '输入需求到生成完整作品的闭环' },
        { index: 9, title: '发展规划', summary: '接入真实模型、模板市场与跨设备协同' },
        { index: 10, title: '团队与分工', summary: '产品、设计、研发与运营协作' },
        { index: 11, title: '阶段成果', summary: '可运行 Demo、完整创作流程与作品管理' },
        { index: 12, title: '未来展望', summary: '让每个人都拥有自己的 AI 创意团队' }
      ]
    };
    return {
      prompt: prompt,
      steps: AGENT_STEPS,
      result: result,
      source: '离线演示'
    };
  }

  private getProjectKeyword(prompt: string): string {
    let value: string = prompt.trim();
    const prefix: string = '共享项目需求：';
    if (value.indexOf(prefix) === 0) {
      value = value.substring(prefix.length);
    }
    const marker: number = value.indexOf('\n已有成果：');
    if (marker >= 0) {
      value = value.substring(0, marker);
    }
    return value.length > 30 ? value.substring(0, 30) + '…' : value;
  }

  private inferOutputs(prompt: string): number[] {
    const value: string = prompt.toLowerCase();
    if (this.hasAny(value, ['创业', '路演', '融资', 'bp', '商业计划', '创新赛', '答辩'])) {
      return [0, 1, 2, 3, 7, 10];
    }
    if (this.hasAny(value, ['教育', '课件', '课堂', '教学', '学习', '作业', '课程'])) {
      return [4, 0, 2, 8, 10, 11];
    }
    if (this.hasAny(value, ['电商', '小红书', '直播', '种草', '商品', '新品', '营销'])) {
      return [0, 1, 3, 5, 6];
    }
    if (this.hasAny(value, ['办公', '会议', '周报', '月报', '报销', '合同', '文档'])) {
      return [7, 8, 9, 10, 11];
    }
    if (this.hasAny(value, ['企业运营', '客服', 'faq', '私域', '用户反馈', '社群'])) {
      return [4, 0, 7, 11];
    }
    if (this.hasAny(value, ['多媒体', '宣传片', '口播', '短视频', 'bgm', '配乐'])) {
      return [0, 1, 3, 5, 6];
    }
    return [0, 1, 2, 3];
  }

  private hasAny(value: string, words: string[]): boolean {
    for (let index: number = 0; index < words.length; index++) {
      if (value.indexOf(words[index]) >= 0) {
        return true;
      }
    }
    return false;
  }
}

export class HybridAIService implements AIService {
  private onlineService: DeepSeekAIService = new DeepSeekAIService();
  private offlineService: MockAIService = new MockAIService();

  async checkStatus(): Promise<AIConnectionStatus> {
    return this.onlineService.checkStatus();
  }

  async chat(message: string, conversationId: number = 0, useKnowledge: boolean = true): Promise<ChatReply> {
    try {
      return await this.onlineService.chat(message, conversationId, useKnowledge);
    } catch (error) {
      const task: CreativeTask = await this.offlineService.createTask(message, [0]);
      return { conversationId: 0, answer: task.result.body };
    }
  }

  async createTask(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    referenceImageUrl: string = ''
  ): Promise<CreativeTask> {
    try {
      return await this.onlineService.createTask(prompt, outputs, referenceImageUrl);
    } catch (error) {
      return await this.offlineService.createTask(prompt, outputs, referenceImageUrl);
    }
  }

  async runAgent(
    prompt: string,
    outputs: number[] = [0, 1, 2, 3],
    useKnowledge: boolean = true
  ): Promise<AgentTask> {
    try {
      return await this.onlineService.runAgent(prompt, outputs, useKnowledge);
    } catch (error) {
      return await this.offlineService.runAgent(prompt, outputs, useKnowledge);
    }
  }

  async queryVideoStatus(taskId: string): Promise<VideoTaskStatus> {
    return await this.onlineService.queryVideoStatus(taskId);
  }
}
