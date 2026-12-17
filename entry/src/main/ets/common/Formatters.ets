export class Formatters {
  static two(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  static formatTimestamp(timestamp: number): string {
    if (timestamp <= 0) {
      return '';
    }
    const date: Date = new Date(timestamp);
    const month: number = date.getMonth() + 1;
    return month.toString() + '月' + date.getDate().toString() + '日 '
      + Formatters.two(date.getHours()) + ':' + Formatters.two(date.getMinutes());
  }
}
