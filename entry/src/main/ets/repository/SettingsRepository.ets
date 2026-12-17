import { common } from '@kit.AbilityKit';
import { AppError } from '../common/AppError';
import { ErrorCode } from '../common/ErrorCode';
import { UrlUtil } from '../common/UrlUtil';
import { HealthResponse } from '../model/Models';
import { ApiService } from '../service/ApiService';
import { ServerConfig } from '../service/ServerConfig';

export class SettingsRepository {
  static async loadServerUrl(context: common.Context | undefined): Promise<string> {
    return await ServerConfig.load(context);
  }

  static async saveServerUrl(context: common.Context | undefined, raw: string): Promise<string> {
    const url: string = SettingsRepository.normalizeAndValidate(raw);
    await ServerConfig.save(context, url);
    return url;
  }

  static async testConnection(raw: string): Promise<HealthResponse> {
    const url: string = SettingsRepository.normalizeAndValidate(raw);
    return await ApiService.requestHealth(url);
  }

  static normalizeAndValidate(raw: string): string {
    const url: string = UrlUtil.normalize(raw);
    if (url.length === 0 || !UrlUtil.isHttpUrl(url)) {
      throw new AppError(ErrorCode.INVALID_SERVER_URL);
    }
    return url;
  }
}
