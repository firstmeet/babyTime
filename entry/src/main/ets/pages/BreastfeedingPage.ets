import router from '@ohos.router';
import { TimerState, BreastfeedingRecord } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import { LiveViewManager } from '../common/LiveViewManager';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

// Initialize AppStorage default if not present
AppStorage.SetOrCreate('bfTimerState', {
  isActive: false,
  side: 'none',
  startTime: 0,
  accumulatedLeft: 0,
  accumulatedRight: 0
});

@Entry
@Component
export struct BreastfeedingPage {
  @StorageLink('bfTimerState') timerState: TimerState = {
    isActive: false,
    side: 'none',
    startTime: 0,
    accumulatedLeft: 0,
    accumulatedRight: 0
  };

  @State currentTimestamp: number = Date.now();
  private tickTimer: number = -1;

  aboutToAppear() {
    this.startLocalTicker();
  }

  onPageHide() {
    this.stopLocalTicker();
  }
  
  onPageShow() {
    this.startLocalTicker();
  }

  startLocalTicker() {
    if (this.tickTimer !== -1) clearInterval(this.tickTimer);
    this.tickTimer = setInterval(() => {
      this.currentTimestamp = Date.now();
    }, 1000);
  }

  stopLocalTicker() {
    if (this.tickTimer !== -1) {
      clearInterval(this.tickTimer);
      this.tickTimer = -1;
    }
  }

  getLeftSeconds(): number {
    let seconds = this.timerState.accumulatedLeft;
    if (this.timerState.isActive && this.timerState.side === 'left') {
      seconds += Math.floor((this.currentTimestamp - this.timerState.startTime) / 1000);
    }
    return seconds;
  }

  getRightSeconds(): number {
    let seconds = this.timerState.accumulatedRight;
    if (this.timerState.isActive && this.timerState.side === 'right') {
      seconds += Math.floor((this.currentTimestamp - this.timerState.startTime) / 1000);
    }
    return seconds;
  }

  async startTimer(side: 'left' | 'right') {
    const now = Date.now();
    let newState: TimerState = {
      isActive: this.timerState.isActive,
      startTime: this.timerState.startTime,
      side: this.timerState.side,
      accumulatedLeft: this.timerState.accumulatedLeft,
      accumulatedRight: this.timerState.accumulatedRight
    };

    if (newState.isActive) {
      const duration = Math.floor((now - newState.startTime) / 1000);
      if (newState.side === 'left') {
        newState.accumulatedLeft += duration;
      } else if (newState.side === 'right') {
        newState.accumulatedRight += duration;
      }
    }

    if (newState.isActive && newState.side === side) {
      newState.isActive = false;
      newState.side = side; 
    } else {
      newState.isActive = true;
      newState.side = side;
      newState.startTime = now;
    }

    this.timerState = newState;
    this.currentTimestamp = now;

    // 启动或更新实况窗
    const liveViewManager = LiveViewManager.getInstance();
    if (newState.isActive) {
      await liveViewManager.startBreastfeedingLiveView(newState);
    } else {
      await liveViewManager.stopLiveView();
    }
  }

  pauseTimer() {
     const now = Date.now();
     let newState: TimerState = {
       isActive: this.timerState.isActive,
       startTime: this.timerState.startTime,
       side: this.timerState.side,
       accumulatedLeft: this.timerState.accumulatedLeft,
       accumulatedRight: this.timerState.accumulatedRight
     };

     if (newState.isActive) {
        const duration = Math.floor((now - newState.startTime) / 1000);
        if (newState.side === 'left') {
            newState.accumulatedLeft += duration;
        } else if (newState.side === 'right') {
            newState.accumulatedRight += duration;
        }
        newState.isActive = false;
     }
     
     this.timerState = newState;
  }
  
  async complete() {
      try {
        const currentBabyId = AppStorage.get<string>('currentBabyId') || 'baby_001';
        const leftSeconds = this.getLeftSeconds();
        const rightSeconds = this.getRightSeconds();
        const totalSeconds = leftSeconds + rightSeconds;

        if (totalSeconds === 0) {
          promptAction.showToast({ message: '请先开始计时', duration: 2000 });
          return;
        }

        // 暂停计时器
        if (this.timerState.isActive) {
          this.pauseTimer();
        }

        const recordRepo = RecordRepository.getInstance();

        // 如果只有一侧有时间，则保存一条记录
        // 如果两侧都有时间，则保存两条记录（分开记录左右侧）
        if (leftSeconds > 0) {
          const leftRecord = new BreastfeedingRecord(
            util.generateRandomUUID(true),
            currentBabyId,
            Date.now() - totalSeconds * 1000, // 计算开始时间
            'User', // Todo: Get current user name
            'left',
            leftSeconds
          );
          await recordRepo.insertRecord(leftRecord);
        }

        if (rightSeconds > 0) {
          const rightRecord = new BreastfeedingRecord(
            util.generateRandomUUID(true),
            currentBabyId,
            Date.now() - totalSeconds * 1000,
            'User',
            'right',
            rightSeconds
          );
          await recordRepo.insertRecord(rightRecord);
        }

        // 重置状态
        this.timerState = {
          isActive: false,
          side: 'none',
          startTime: 0,
          accumulatedLeft: 0,
          accumulatedRight: 0
        };

        // 停止实况窗
        const liveViewManager = LiveViewManager.getInstance();
        await liveViewManager.stopLiveView();

        promptAction.showToast({ message: '哺乳记录已保存', duration: 2000 });
        router.back();
      } catch (error) {
        console.error('[BreastfeedingPage] Failed to save record:', JSON.stringify(error));
        promptAction.showToast({ message: '保存失败', duration: 2000 });
      }
  }

  formatTime(seconds: number): string {
    const m = Math.floor(seconds / 60).toString().padStart(2, '0');
    const s = (seconds % 60).toString().padStart(2, '0');
    return `${m}:${s}`;
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
        
        Text('哺乳计时')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 40 })
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      .backgroundColor($r('app.color.card_layer'))
      .shadow({ radius: 2, color: '#10000000', offsetY: 1 })

      // Timer Display Area
      Column() {
          Row() {
             // Left Circle
             Column() {
               Text('左侧').fontSize(18).fontColor($r('app.color.text_primary')).margin({ bottom: 8 })
               Text(this.formatTime(this.getLeftSeconds()))
                 .fontSize(32).fontWeight(FontWeight.Bold)
                 .fontFamily('Monospace')
                 .fontColor(this.timerState.side === 'left' ? $r('app.color.brand_peach') : $r('app.color.text_primary'))
                 .animation({ curve: Curve.FastOutSlowIn })
             }
             .onClick(() => this.startTimer('left'))
             .width(150).height(150)
             .borderRadius(75)
             .backgroundColor(this.timerState.side === 'left' && this.timerState.isActive ? '#FFF3E0' : $r('app.color.bg_layer'))
             .border({ width: 2, color: this.timerState.side === 'left' ? $r('app.color.brand_peach') : 'transparent' })
             .justifyContent(FlexAlign.Center)
             .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })

             // Right Circle
             Column() {
               Text('右侧').fontSize(18).fontColor($r('app.color.text_primary')).margin({ bottom: 8 })
               Text(this.formatTime(this.getRightSeconds()))
                 .fontSize(32).fontWeight(FontWeight.Bold)
                 .fontFamily('Monospace')
                 .fontColor(this.timerState.side === 'right' ? $r('app.color.brand_peach') : $r('app.color.text_primary'))
                 .animation({ curve: Curve.FastOutSlowIn })
             }
             .onClick(() => this.startTimer('right'))
             .width(150).height(150)
             .borderRadius(75)
             .backgroundColor(this.timerState.side === 'right' && this.timerState.isActive ? '#FFF3E0' : $r('app.color.bg_layer'))
             .border({ width: 2, color: this.timerState.side === 'right' ? $r('app.color.brand_peach') : 'transparent' })
             .justifyContent(FlexAlign.Center)
             .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
          .margin({ top: 60, bottom: 60 })

          // Total Time
          Text(`总时长: ${this.formatTime(this.getLeftSeconds() + this.getRightSeconds())}`)
            .fontSize(24)
            .fontWeight(FontWeight.Medium)
            .fontFamily('Monospace')
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 40 })

          // Controls
          Row() {
            Button(this.timerState.isActive ? '暂停' : '继续/开始')
              .onClick(() => {
                 if (this.timerState.isActive) {
                     this.pauseTimer();
                 } else {
                     if (this.timerState.side === 'none') {
                         this.startTimer('left');
                     } else {
                         this.startTimer(this.timerState.side);
                     }
                 }
              })
              .width(140).height(50)
              .backgroundColor(this.timerState.isActive ? $r('app.color.status_caution') : $r('app.color.brand_peach'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(18)
            
            Button('完成')
              .onClick(() => {
                this.complete();
              })
              .width(140).height(50)
              .backgroundColor($r('app.color.brand_mint'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(18)
              .margin({ left: 24 })
          }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor(this.timerState.isActive ? '#FFF8E1' : '#FFFFFF') // White -> Light Peach (simulated with very light yellow/orange)
      .animation({ duration: 300 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}
