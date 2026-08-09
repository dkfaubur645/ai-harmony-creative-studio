import { http } from '@kit.NetworkKit';
import { ApiConfig } from '../common/ApiConfig';
import { CreativeResult } from '../model/WorkModel';

export interface PPTConversationMessage {
  role: string;
  content: string;
}

export interface PPTConversationReply {
  reply: string;
  ready: boolean;
}

interface PPTGenerateResponse {
  model: string;
  result: CreativeResult;
}

interface PPTConversationRequest {
  messages: PPTConversationMessage[];
}

export class PPTConversationService {
  private async post<T>(path: string, body: object): Promise<T> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + path,
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify(body),
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('AI服务暂时不可用（' + response.responseCode.toString() + '）');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as T;
    } finally {
      request.destroy();
    }
  }

  async chat(messages: PPTConversationMessage[]): Promise<PPTConversationReply> {
    const body: PPTConversationRequest = { messages: messages };
    return await this.post<PPTConversationReply>('/api/ppt/chat', body);
  }

  async generate(messages: PPTConversationMessage[]): Promise<CreativeResult> {
    const body: PPTConversationRequest = { messages: messages };
    const response: PPTGenerateResponse =
      await this.post<PPTGenerateResponse>('/api/ppt/generate', body);
    return response.result;
  }
}
