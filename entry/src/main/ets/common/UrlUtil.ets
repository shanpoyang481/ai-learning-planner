export class UrlUtil {
  static normalize(raw: string): string {
    let url: string = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  static isHttpUrl(url: string): boolean {
    return url.startsWith('http://') || url.startsWith('https://');
  }
}
