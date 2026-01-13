/**
 * 数据库配置接口
 */
export interface StoreConfig {
  name: string;
  securityLevel: number;
}

export class Constants {
  // UI Layout
  static readonly BORDER_RADIUS_L: number = 24;
  static readonly BORDER_RADIUS_M: number = 16;
  static readonly BORDER_RADIUS_S: number = 8;
  
  static readonly PADDING_L: number = 24;
  static readonly PADDING_M: number = 16;
  static readonly PADDING_S: number = 8;
  
  static readonly RECORD_BUTTON_SIZE: number = 80;

  // Animation
  static readonly ANIMATION_DURATION_NORMAL: number = 300;
  static readonly ANIMATION_DURATION_LONG: number = 350;

  // Database
  static readonly DB_NAME: string = 'BabyTime.db';
  static readonly STORE_CONFIG: StoreConfig = {
    name: 'BabyTime.db',
    securityLevel: 1 // S1
  };
  
  // Storage Keys
  static readonly KEY_BF_TIMER_STATE: string = 'bfTimerState';
  static readonly KEY_CURRENT_BABY_ID: string = 'currentBabyId';
}
