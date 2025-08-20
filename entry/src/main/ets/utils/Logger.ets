import { hilog } from '@kit.PerformanceAnalysisKit';

export   class Logger {
  private domain: number;
  private prefix: string;

  constructor(prefix: string = '', domain: number = 0xFF00) {
    this.prefix = prefix;
    this.domain = domain;
  }

  // 格式化 args 为字符串
  private formatArgs(args: string[]): string {
    return args.map(arg => {
      if (typeof arg === 'object') {
        try {
          return JSON.stringify(arg);
        } catch {
          return '[Object]';
        }
      }
      return String(arg);
    }).join(' ');
  }

  debug(...args: string[]): void {
    hilog.debug(this.domain, this.prefix, '%{public}s', this.formatArgs(args));
  }

  info(...args: string[]): void {
    hilog.info(this.domain, this.prefix, '%{public}s', this.formatArgs(args));
  }

  warn(...args: string[]): void {
    hilog.warn(this.domain, this.prefix, '%{public}s', this.formatArgs(args));
  }

  error(...args: string[]): void {
    hilog.error(this.domain, this.prefix, '%{public}s', this.formatArgs(args));
  }
}


