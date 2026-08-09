import { http } from '@kit.NetworkKit';
import { ApiConfig } from '../common/ApiConfig';

export interface KnowledgeItem {
  id: number;
  title: string;
  preview: string;
  createdAt: string;
}

export interface KnowledgeUploadResult {
  id: number;
  title: string;
  preview: string;
  createdAt: string;
}

export class KnowledgeService {
  async list(): Promise<KnowledgeItem[]> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/knowledge',
        {
          method: http.RequestMethod.GET,
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode !== 200) {
        throw new Error('知识库读取失败');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as KnowledgeItem[];
    } finally {
      request.destroy();
    }
  }

  async add(title: string, content: string): Promise<void> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/knowledge',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          extraData: JSON.stringify({ title: title, content: content }),
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('知识库保存失败');
      }
    } finally {
      request.destroy();
    }
  }

  async delete(documentId: number): Promise<void> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/knowledge/' + documentId.toString(),
        {
          method: http.RequestMethod.DELETE,
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('知识资料删除失败');
      }
    } finally {
      request.destroy();
    }
  }

  async upload(filePath: string, fileName: string): Promise<KnowledgeUploadResult> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const lowerName: string = fileName.toLowerCase();
      const suffix: string = lowerName.endsWith('.pdf') ? 'application/pdf' :
        (lowerName.endsWith('.xls') ? 'application/vnd.ms-excel' :
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      const response: http.HttpResponse = await request.request(
        ApiConfig.API_BASE_URL + '/api/knowledge/upload',
        {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'multipart/form-data' },
          multiFormDataList: [
            {
              name: 'file',
              contentType: suffix,
              filePath: filePath,
              remoteFileName: fileName
            }
          ],
          connectTimeout: ApiConfig.CONNECT_TIMEOUT,
          readTimeout: ApiConfig.READ_TIMEOUT
        }
      );
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('文件解析失败（' + response.responseCode.toString() + '）');
      }
      const raw: string = typeof response.result === 'string'
        ? response.result
        : JSON.stringify(response.result);
      return JSON.parse(raw) as KnowledgeUploadResult;
    } finally {
      request.destroy();
    }
  }
}
