/**
 * 体重范围接口
 */
interface WeightRange {
  min: number;
  max: number;
}

/**
 * 工具类 - 提供日期计算、格式化等通用功能
 */
export class Utils {
  /**
   * 计算月龄
   */
  public static getMonthAge(birthDate: number): number {
    const diffTime = Date.now() - birthDate;
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24));
    return Math.floor(diffDays / 30);
  }

  /**
   * 计算天数
   */
  public static getDayAge(birthDate: number): number {
    const diffTime = Date.now() - birthDate;
    return Math.floor(diffTime / (1000 * 60 * 60 * 24));
  }

  /**
   * 获取成长阶段文本
   */
  public static getStageText(birthDate: number): string {
    const months = Utils.getMonthAge(birthDate);
    if (months < 1) return '新生儿期';
    if (months <= 3) return '月子期';
    if (months <= 12) return '婴儿期';
    if (months <= 36) return '幼儿期';
    return '学龄前';
  }

  /**
   * 格式化日期
   */
  public static formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  /**
   * 格式化时间
   */
  public static formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
  }

  /**
   * 格式化日期时间
   */
  public static formatDateTime(timestamp: number): string {
    return `${Utils.formatDate(timestamp)} ${Utils.formatTime(timestamp)}`;
  }

  /**
   * 计算时间差（友好显示）
   */
  public static getTimeDiff(timestamp: number): string {
    const diff = Date.now() - timestamp;
    const seconds = Math.floor(diff / 1000);
    const minutes = Math.floor(seconds / 60);
    const hours = Math.floor(minutes / 60);
    const days = Math.floor(hours / 24);

    if (days > 0) return `${days}天前`;
    if (hours > 0) return `${hours}小时前`;
    if (minutes > 0) return `${minutes}分钟前`;
    return '刚刚';
  }

  /**
   * 格式化时长（秒 -> HH:MM:SS）
   */
  public static formatDuration(seconds: number): string {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;

    if (hours > 0) {
      return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
    }
    return `${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  /**
   * 获取今天的开始时间戳
   */
  public static getTodayStart(): number {
    const now = new Date();
    now.setHours(0, 0, 0, 0);
    return now.getTime();
  }

  /**
   * 获取今天的结束时间戳
   */
  public static getTodayEnd(): number {
    const now = new Date();
    now.setHours(23, 59, 59, 999);
    return now.getTime();
  }

  /**
   * 判断是否是今天
   */
  public static isToday(timestamp: number): boolean {
    const date = new Date(timestamp);
    const today = new Date();
    return date.getDate() === today.getDate() &&
           date.getMonth() === today.getMonth() &&
           date.getFullYear() === today.getFullYear();
  }

  /**
   * 生成随机颜色
   */
  public static getRandomColor(): string {
    const colors = ['#FFD3B6', '#A8E6CF', '#FF8B94', '#DCEDC1', '#FFF8E1'];
    return colors[Math.floor(Math.random() * colors.length)];
  }

  /**
   * 计算BMI（体重kg / 身高m²）
   */
  public static calculateBMI(weight: number, height: number): number {
    if (height === 0) return 0;
    const heightInMeters = height / 100;
    return parseFloat((weight / (heightInMeters * heightInMeters)).toFixed(2));
  }

  /**
   * 验证数据合理性
   */
  public static validateGrowthData(type: 'weight' | 'height' | 'head', value: number, monthAge: number): boolean {
    // 简化的验证逻辑
    switch (type) {
      case 'weight':
        return value > 0 && value < 30; // kg
      case 'height':
        return value > 0 && value < 150; // cm
      case 'head':
        return value > 0 && value < 60; // cm
      default:
        return true;
    }
  }

  /**
   * 获取WHO标准体重范围（简化版）
   */
  public static getWeightRange(monthAge: number, gender: 'male' | 'female'): WeightRange {
    // 这是非常简化的示例，实际应该使用WHO完整标准
    const base = gender === 'male' ? 3.5 : 3.3;
    const range: WeightRange = {
      min: base + monthAge * 0.5,
      max: base + monthAge * 0.7
    };
    return range;
  }
}
