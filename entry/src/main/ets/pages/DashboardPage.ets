import { StatusCard } from '../components/StatusCard';
import { TimelineItem } from '../components/TimelineItem';
import { Record, TimerState } from '../model/Types';
import { RecordRepository } from '../model/RecordRepository';
import router from '@ohos.router';
import { Constants } from '../common/Constants';

@Component
export struct DashboardPage {
  @State records: Record[] = [];
  @StorageLink('isDrawerOpen') isDrawerOpen: boolean = false;
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  @StorageLink('bfTimerState') timerState: TimerState = {
    isActive: false,
    side: 'none',
    startTime: 0,
    accumulatedLeft: 0,
    accumulatedRight: 0
  };
  @State currentTime: number = Date.now();
  private refreshTimer: number = -1;

  async aboutToAppear() {
    await this.loadRecords();
    this.startRefreshTimer();
  }

  aboutToDisappear() {
    this.stopRefreshTimer();
  }

  startRefreshTimer() {
    if (this.refreshTimer !== -1) clearInterval(this.refreshTimer);
    this.refreshTimer = setInterval(() => {
      this.currentTime = Date.now();
    }, 1000);
  }

  stopRefreshTimer() {
    if (this.refreshTimer !== -1) {
      clearInterval(this.refreshTimer);
      this.refreshTimer = -1;
    }
  }

  async loadRecords() {
    try {
      const recordRepo = RecordRepository.getInstance();
      this.records = await recordRepo.getRecordsByBabyId(this.currentBabyId);
    } catch (error) {
      console.error('[DashboardPage] Failed to load records:', JSON.stringify(error));
    }
  }

  getElapsedTime(): string {
    if (!this.timerState.isActive) {
      return '--:--';
    }
    const totalSeconds = Math.floor((this.currentTime - this.timerState.startTime) / 1000)
      + this.timerState.accumulatedLeft + this.timerState.accumulatedRight;
    const minutes = Math.floor(totalSeconds / 60);
    const seconds = totalSeconds % 60;
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  }

  getSideText(): string {
    if (this.timerState.side === 'left') return 'L';
    if (this.timerState.side === 'right') return 'R';
    return '';
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // Header
        Row() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
             Column() {
               Divider().strokeWidth(2).width(18).color($r('app.color.text_primary')).margin(2)
               Divider().strokeWidth(2).width(18).color($r('app.color.text_primary')).margin(2)
               Divider().strokeWidth(2).width(18).color($r('app.color.text_primary')).margin(2)
             }
          }
          .width(40)
          .height(40)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.isDrawerOpen = !this.isDrawerOpen;
          })

          Text('Tim (2个月)')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .margin({ right: 40 }) 
        }
        .width('100%')
        .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M, top: 12, bottom: 4 })
        
        // Live View (Top) - Only show when timer is active
        if (this.timerState.isActive) {
          Row() {
            Text(`哺乳计时 ${this.getSideText()} ${this.getElapsedTime()}`)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .fontFamily('Monospace')
          }
          .width('90%')
          .height(36)
          .backgroundColor($r('app.color.brand_peach'))
          .borderRadius(18)
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 12 })
          .shadow({ radius: 4, color: '#40FFD3B6', offsetY: 2 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/BreastfeedingPage' });
          })
          .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })
        }


        // Status Cards Row
        Row() {
          StatusCard({ title: '上次喂奶', timeAgo: '30m' })
          StatusCard({ title: '上次换尿布', timeAgo: '2h', isAlert: true })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
        .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M, bottom: Constants.PADDING_M })

        // Timeline Title
        Text('今日动态')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .padding({ left: Constants.PADDING_M, top: Constants.PADDING_S, bottom: Constants.PADDING_S })
          .textAlign(TextAlign.Start)

        // Timeline
        List() {
          ForEach(this.records, (item: Record) => {
            ListItem() {
              TimelineItem({ record: item })
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
      .width('100%')
      .height('100%')

      // FAB
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('+')
          .fontSize(30)
          .fontColor($r('app.color.text_primary'))
      }
      .width(56)
      .height(56)
      .backgroundColor($r('app.color.brand_mint'))
      .margin({ right: 24, bottom: 24 })
      .shadow({ radius: 6, color: '#40A8E6CF', offsetY: 4 })
      .bindMenu([
        {
          value: '母乳',
          action: () => {
            router.pushUrl({ url: 'pages/BreastfeedingPage' });
          }
        },
        {
          value: '瓶喂',
          action: () => {
            router.pushUrl({ url: 'pages/BottlePage' });
          }
        },
        {
          value: '换尿布',
          action: () => {
            router.pushUrl({ url: 'pages/DiaperPage' });
          }
        },
        {
          value: '睡觉',
          action: () => {
            router.pushUrl({ url: 'pages/SleepPage' });
          }
        },
        {
          value: '喂药',
          action: () => {
            router.pushUrl({ url: 'pages/MedicinePage' });
          }
        },
        {
          value: '生长记录',
          action: () => {
            router.pushUrl({ url: 'pages/GrowthPage' });
          }
        }
      ])
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
