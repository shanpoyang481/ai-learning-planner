import { http } from '@kit.NetworkKit';
import { AppError } from '../common/AppError';
import { ErrorCode } from '../common/ErrorCode';
import { HealthResponse, PlanResponse, StudentInfo } from '../model/Models';
import { HttpClient, HttpRequestOptions, HttpResult } from './HttpClient';
import { JsonMapper } from './JsonMapper';

export class ApiService {
  static async requestHealth(serverUrl: string): Promise<HealthResponse> {
    if (serverUrl.length === 0) {
      throw new AppError(ErrorCode.INVALID_SERVER_URL);
    }
    const options: HttpRequestOptions = ApiService.options(
      serverUrl + '/api/health', http.RequestMethod.GET, '', 6000, 8000);
    const result: HttpResult = await HttpClient.requestText(options);
    if (result.status < 200 || result.status >= 300) {
      throw new AppError(ErrorCode.HTTP_ERROR, '后端服务返回异常（HTTP ' + result.status + '）');
    }
    const health: HealthResponse = JsonMapper.parseHealthResponse(result.body);
    if (health.status !== 'ok') {
      throw new AppError(ErrorCode.INVALID_RESPONSE, '返回内容不是本应用的服务器，请检查地址是否正确');
    }
    return health;
  }

  static async requestPlan(serverUrl: string, student: StudentInfo): Promise<PlanResponse> {
    if (serverUrl.length === 0) {
      throw new AppError(ErrorCode.INVALID_SERVER_URL);
    }
    const options: HttpRequestOptions = ApiService.options(
      serverUrl + '/api/plan', http.RequestMethod.POST, JSON.stringify(student), 10000, 150000);
    const result: HttpResult = await HttpClient.requestText(options);

    let parsed: PlanResponse | null = null;
    try {
      parsed = JsonMapper.parsePlanResponse(result.body);
    } catch (err) {
      parsed = null;
    }

    if (result.status >= 200 && result.status < 300) {
      if (parsed !== null) {
        return parsed;
      }
      throw new AppError(ErrorCode.INVALID_RESPONSE);
    }
    if (parsed !== null && parsed.message.length > 0) {
      return parsed;
    }
    if (result.status === 404) {
      throw new AppError(ErrorCode.HTTP_ERROR, '接口不存在（404），请检查服务器地址是否正确');
    }
    throw new AppError(ErrorCode.HTTP_ERROR, '后端服务返回异常（HTTP ' + result.status + '），请稍后重试');
  }

  private static options(url: string, method: http.RequestMethod, body: string,
    connectTimeout: number, readTimeout: number): HttpRequestOptions {
    const options: HttpRequestOptions = new HttpRequestOptions();
    options.url = url;
    options.method = method;
    options.body = body;
    options.connectTimeout = connectTimeout;
    options.readTimeout = readTimeout;
    return options;
  }
}
