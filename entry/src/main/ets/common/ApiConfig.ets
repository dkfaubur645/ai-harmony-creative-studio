export class ApiConfig {
  // 真机联调执行：hdc rport tcp:8790 tcp:8787
  static readonly API_BASE_URL: string = 'http://127.0.0.1:8790';
  static readonly HEALTH_URL: string = ApiConfig.API_BASE_URL + '/health';
  static readonly CREATIVE_API_URL: string = ApiConfig.API_BASE_URL + '/api/create';
  static getDownloadUrl(relativeUrl: string): string {
    return relativeUrl.startsWith('/') ? ApiConfig.API_BASE_URL + relativeUrl : relativeUrl;
  }
  static readonly CONNECT_TIMEOUT: number = 10000;
  // 图片与 PPT 生成通常需要 60—120 秒，避免模型已成功但客户端提前超时。
  static readonly READ_TIMEOUT: number = 180000;
}
