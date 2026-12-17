import { ErrorCode } from './ErrorCode';
import { ErrorMessages } from './ErrorMessages';

export class AppError extends Error {
  code: ErrorCode = ErrorCode.UNKNOWN;
  userMessage: string = '';
  detail: string = '';

  constructor(code: ErrorCode, message?: string, detail?: string) {
    const resolved: string = message !== undefined && message.length > 0 ? message : ErrorMessages.of(code);
    super(resolved);
    this.code = code;
    this.userMessage = resolved;
    this.detail = detail !== undefined ? detail : '';
  }
}

export class AppErrors {
  static from(error: Error): AppError {
    if (error instanceof AppError) {
      return error;
    }
    const message: string = error.message.length > 0 ? error.message : ErrorMessages.of(ErrorCode.UNKNOWN);
    return new AppError(ErrorCode.UNKNOWN, message);
  }

  static message(error: Error): string {
    return AppErrors.from(error).userMessage;
  }
}
