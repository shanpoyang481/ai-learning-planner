import { ErrorCode } from './ErrorCode';

export class ErrorMessages {
  static of(code: ErrorCode): string {
    if (code === ErrorCode.INVALID_SERVER_URL) {
      return '服务器地址需以 http:// 或 https:// 开头';
    }
    if (code === ErrorCode.INVALID_INPUT) {
      return '请检查输入内容后重试';
    }
    if (code === ErrorCode.NETWORK_UNREACHABLE) {
      return '网络异常，请检查网络与服务器地址后重试';
    }
    if (code === ErrorCode.HTTP_ERROR) {
      return '后端服务返回异常，请稍后重试';
    }
    if (code === ErrorCode.INVALID_RESPONSE) {
      return '后端返回了无法解析的内容，请检查服务版本是否匹配';
    }
    if (code === ErrorCode.SERVER_BUSINESS) {
      return '生成失败，请稍后重试';
    }
    if (code === ErrorCode.STORAGE_ERROR) {
      return '本地数据读写失败';
    }
    return '操作失败，请稍后重试';
  }
}
