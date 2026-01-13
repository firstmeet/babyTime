import router from '@ohos.router';
import { Record, RecordType } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

/**
 * 睡眠状态接口
 */
interface SleepState {
  isSleeping: boolean;
  startTime: number;
}

@Entry
@Component
export struct SleepPage {
  @State isSleeping: boolean = false;
  @State sleepStartTime: number = 0;
  @State currentTime: number = Date.now();
  @State note: string = '';
  
  private timer: number = -1;

  aboutToAppear() {
    // 检查是否有未完成的睡眠记录
    const savedSleepState = AppStorage.get<string>('sleepState');
    if (savedSleepState) {
      const state = JSON.parse(savedSleepState) as SleepState;
      this.isSleeping = state.isSleeping;
      this.sleepStartTime = state.startTime;
      this.startTimer();
    }
  }

  aboutToDisappear() {
    this.stopTimer();
  }

  startTimer() {
    if (this.timer !== -1) clearInterval(this.timer);
    this.timer = setInterval(() => {
      this.currentTime = Date.now();
    }, 1000);
  }

  stopTimer() {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  startSleep() {
    this.isSleeping = true;
    this.sleepStartTime = Date.now();
    
    // 保存状态
    AppStorage.setOrCreate('sleepState', JSON.stringify({
      isSleeping: true,
      startTime: this.sleepStartTime
    }));

    this.startTimer();
    promptAction.showToast({ message: '开始记录睡眠', duration: 2000 });
  }

  async endSleep() {
    if (!this.isSleeping) return;

    try {
      const currentBabyId = AppStorage.get<string>('currentBabyId') || 'baby_001';
      const recordRepo = RecordRepository.getInstance();

      const record = new Record(
        util.generateRandomUUID(true),
        currentBabyId,
        RecordType.SLEEP,
        this.sleepStartTime,
        'User'
      );
      record.endTime = Date.now();
      record.note = this.note.trim() || undefined;

      await recordRepo.insertRecord(record);

      // 清除保存的状态
      AppStorage.delete('sleepState');

      this.isSleeping = false;
      this.sleepStartTime = 0;
      this.note = '';
      this.stopTimer();

      promptAction.showToast({ message: '睡眠记录已保存', duration: 2000 });
      router.back();
    } catch (error) {
      console.error('[SleepPage] Failed to save record:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  getSleepDuration(): string {
    if (!this.isSleeping) return '00:00:00';
    const seconds = Math.floor((this.currentTime - this.sleepStartTime) / 1000);
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = seconds % 60;
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => {
            if (this.isSleeping) {
              promptAction.showDialog({
                title: '提醒',
                message: '睡眠记录正在进行中，确定要返回吗？',
                buttons: [
                  { text: '取消', color: '#999999' },
                  { text: '确定', color: $r('app.color.brand_peach') }
                ]
              }).then((data) => {
                if (data.index === 1) {
                  router.back();
                }
              });
            } else {
              router.back();
            }
          })
        
        Text('睡眠记录')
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

      // Content
      Column() {
        // Sleep Icon & Status
        Column() {
          // Moon Icon (Simplified)
          Stack() {
            Circle({ width: 120, height: 120 })
              .fill($r('app.color.brand_peach'))
              .opacity(0.2)
            
            Text('🌙')
              .fontSize(60)
          }
          .margin({ top: 60, bottom: 30 })

          // Duration Display
          Text(this.getSleepDuration())
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontFamily('Monospace')
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 20 })
            .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })

          // Status Text
          Text(this.isSleeping ? '宝宝正在睡觉...' : '开始记录睡眠')
            .fontSize(18)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
            .margin({ bottom: 40 })
        }

        // Note Input (only when sleeping)
        if (this.isSleeping) {
          Column() {
            Text('备注（可选）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextArea({ placeholder: '记录睡眠质量、环境等', text: this.note })
              .onChange((value: string) => {
                this.note = value;
              })
              .width('100%')
              .height(100)
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 30 })
          }
          .width('85%')
        }

        // Action Button
        if (!this.isSleeping) {
          Button('开始睡眠')
            .onClick(() => {
              this.startSleep();
            })
            .width('85%')
            .height(50)
            .backgroundColor($r('app.color.brand_peach'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(18)
        } else {
          Row() {
            Button('继续睡眠')
              .onClick(() => {
                // Do nothing, just keep timing
                promptAction.showToast({ message: '继续记录中...', duration: 1500 });
              })
              .width(140)
              .height(50)
              .backgroundColor($r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(16)

            Button('宝宝醒了')
              .onClick(() => {
                this.endSleep();
              })
              .width(140)
              .height(50)
              .backgroundColor($r('app.color.brand_mint'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(16)
              .margin({ left: 24 })
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding(Constants.PADDING_L)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
