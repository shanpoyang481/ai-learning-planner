import { http } from '@kit.NetworkKit';
import { AppError } from '../common/AppError';
import { ErrorCode } from '../common/ErrorCode';
import { ErrorMessages } from '../common/ErrorMessages';

export class HttpRequestOptions {
  url: string = '';
  method: http.RequestMethod = http.RequestMethod.GET;
  body: string = '';
  connectTimeout: number = 10000;
  readTimeout: number = 15000;
}

export class HttpResult {
  status: number = 0;
  body: string = '';
}

export class HttpClient {
  static async requestText(options: HttpRequestOptions): Promise<HttpResult> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const headers: Record<string, string> = {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      };
      const requestOptions: http.HttpRequestOptions = {
        method: options.method,
        header: headers,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: options.connectTimeout,
        readTimeout: options.readTimeout
      };
      if (options.body.length > 0) {
        requestOptions.extraData = options.body;
      }

      let response: http.HttpResponse;
      try {
        response = await request.request(options.url, requestOptions);
      } catch (err) {
        let detail: string = '';
        if (err instanceof Error) {
          detail = err.message;
        }
        throw new AppError(ErrorCode.NETWORK_UNREACHABLE,
          ErrorMessages.of(ErrorCode.NETWORK_UNREACHABLE), detail);
      }

      const result: HttpResult = new HttpResult();
      result.status = Number(response.responseCode);
      if (typeof response.result === 'string') {
        result.body = response.result;
      } else if (response.result !== undefined && response.result !== null) {
        result.body = JSON.stringify(response.result);
      }
      return result;
    } finally {
      request.destroy();
    }
  }
}
