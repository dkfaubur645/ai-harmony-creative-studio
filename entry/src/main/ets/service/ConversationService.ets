import { http } from '@kit.NetworkKit';
import { ApiConfig } from '../common/ApiConfig';

export interface ConversationSummary {
  id: number;
  title: string;
  preview: string;
  messageCount: number;
  updatedAt: string;
}

export interface ConversationMessage {
  role: string;
  content: string;
}

export interface ConversationDetail {
  conversationId: number;
  messages: ConversationMessage[];
}

export class ConversationService {
  async list(): Promise<ConversationSummary[]> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/conversations',
        {
          method: http.RequestMethod.GET,
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode !== 200) {
        throw new Error('历史对话读取失败');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as ConversationSummary[];
    } finally {
      request.destroy();
    }
  }

  async detail(conversationId: number): Promise<ConversationDetail> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/conversations/' + conversationId.toString(),
        {
          method: http.RequestMethod.GET,
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode !== 200) {
        throw new Error('历史对话恢复失败');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as ConversationDetail;
    } finally {
      request.destroy();
    }
  }
}
