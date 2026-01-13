import { TimerState } from '../model/Types';
import { Want, wantAgent } from '@kit.AbilityKit';
import { liveViewManager } from '@kit.LiveViewKit';

const LIVE_VIEW_ID = 1001; // 哺乳计时实况窗 ID

export class LiveViewManager {
  private static instance: LiveViewManager;
  private isLiveViewActive: boolean = false;
  private currentLiveViewId: number = LIVE_VIEW_ID;
  private currentLiveView: liveViewManager.LiveView | null = null;

  private constructor() {}

  public static getInstance(): LiveViewManager {
    if (!LiveViewManager.instance) {
      LiveViewManager.instance = new LiveViewManager();
    }
    return LiveViewManager.instance;
  }

  /**
   * 启动哺乳计时实况窗
   */
  public async startBreastfeedingLiveView(timerState: TimerState): Promise<void> {
    try {
      // 检查设备是否支持实况窗
      const isEnabled = await liveViewManager.isLiveViewEnabled();
      if (!isEnabled) {
        console.warn('[LiveViewManager] Live view is not enabled on this device');
        return;
      }

      if (this.isLiveViewActive) {
        await this.updateBreastfeedingLiveView(timerState);
        return;
      }

      const liveView = await this.buildBreastfeedingLiveView(timerState);
      const result = await liveViewManager.startLiveView(liveView);
      
      this.currentLiveView = liveView; // 缓存当前 LiveView
      console.info('[LiveViewManager] Live view started successfully:', JSON.stringify(result));
      this.isLiveViewActive = true;
    } catch (error) {
      console.error('[LiveViewManager] Failed to start live view:', JSON.stringify(error));
      // 非关键功能，失败不阻断主流程
    }
  }

  /**
   * 更新哺乳计时实况窗
   */
  public async updateBreastfeedingLiveView(timerState: TimerState): Promise<void> {
    try {
      if (!this.isLiveViewActive) {
        return;
      }

      const liveView = await this.buildBreastfeedingLiveView(timerState);
      await liveViewManager.updateLiveView(liveView);
      
      this.currentLiveView = liveView; // 更新缓存
      console.info('[LiveViewManager] Live view updated successfully');
    } catch (error) {
      console.error('[LiveViewManager] Failed to update live view:', JSON.stringify(error));
    }
  }

  /**
   * 停止实况窗
   */
  public async stopLiveView(): Promise<void> {
    try {
      if (!this.isLiveViewActive || !this.currentLiveView) {
        this.isLiveViewActive = false;
        this.currentLiveView = null;
        return;
      }

      await liveViewManager.stopLiveView(this.currentLiveView);
      console.info('[LiveViewManager] Live view stopped successfully');
      this.isLiveViewActive = false;
      this.currentLiveView = null;
    } catch (error) {
      console.error('[LiveViewManager] Failed to stop live view:', JSON.stringify(error));
      this.isLiveViewActive = false;
      this.currentLiveView = null;
    }
  }

  /**
   * 构建哺乳计时实况窗数据
   */
  private async buildBreastfeedingLiveView(timerState: TimerState): Promise<liveViewManager.LiveView> {
    const elapsedSeconds = timerState.isActive 
      ? Math.floor((Date.now() - timerState.startTime) / 1000)
      : 0;
    const totalSeconds = timerState.accumulatedLeft + timerState.accumulatedRight + elapsedSeconds;
    
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;
    const timeText = `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    
    const sideText = timerState.side === 'left' ? '左侧' : timerState.side === 'right' ? '右侧' : '暂停';
    const leftMinutes = Math.floor(timerState.accumulatedLeft / 60);
    const rightMinutes = Math.floor(timerState.accumulatedRight / 60);

    return {
      id: this.currentLiveViewId,
      event: "BABY_CARE", // 自定义育儿场景
      liveViewData: {
        primary: {
          title: "哺乳计时中",
          content: [
            { text: sideText + " " },
            { text: timeText, textColor: "#FFFFD3B6" }, // 品牌桃色
            { text: " | 左 " },
            { text: `${leftMinutes}min`, textColor: "#FFA8E6CF" }, // 品牌绿色
            { text: " 右 " },
            { text: `${rightMinutes}min`, textColor: "#FFA8E6CF" }
          ],
          keepTime: 60, // 保持60秒（会自动刷新）
          clickAction: await this.buildWantAgent()
        }
      }
    };
  }

  /**
   * 构建 WantAgent（点击实况窗后跳转到应用）
   */
  private async buildWantAgent(): Promise<Want> {
    try {
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: 'com.song.babytime',
            abilityName: 'EntryAbility',
            parameters: {
              targetPage: 'pages/BreastfeedingPage' // 跳转到哺乳计时页面
            }
          } as Want
        ],
        actionType: wantAgent.OperationType.START_ABILITIES,
        requestCode: 0,
        actionFlags: [wantAgent.WantAgentFlags.UPDATE_PRESENT_FLAG]
      };
      const agent = await wantAgent.getWantAgent(wantAgentInfo);
      return agent;
    } catch (error) {
      console.error('[LiveViewManager] Failed to build want agent:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 检查实况窗是否激活
   */
  public isActive(): boolean {
    return this.isLiveViewActive;
  }
}
