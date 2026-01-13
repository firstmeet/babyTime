import { StatusCard } from '../components/StatusCard';
import { TimelineItem } from '../components/TimelineItem';
import { Record, TimerState, RecordType } from '../model/Types';
import { RecordRepository } from '../model/RecordRepository';
import router from '@ohos.router';
import { Constants } from '../common/Constants';

@Component
export struct DashboardPage {
  @State records: Record[] = this.getInitialMockData();
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  @StorageLink('bfTimerState') timerState: TimerState = {
    isActive: false,
    side: 'none',
    startTime: 0,
    accumulatedLeft: 0,
    accumulatedRight: 0
  };
  @State currentTime: number = Date.now();
  @State fabScale: number = 1.0;
  @State fabOpacity: number = 0.3;
  @State showQuickMenu: boolean = false;
  private refreshTimer: number = -1;
  private breathTimer: number = -1;

  getInitialMockData(): Record[] {
    // 初始化时提供假数据
    const now = Date.now();
    const record1 = new Record('init_1', 'baby_001', RecordType.BREASTFEEDING, now - 60 * 60 * 1000, '妈妈');
    record1.endTime = now - 45 * 60 * 1000;
    
    const record2 = new Record('init_2', 'baby_001', RecordType.DIAPER, now - 2 * 60 * 60 * 1000, '爸爸');
    record2.endTime = now - 2 * 60 * 60 * 1000;
    
    const record3 = new Record('init_3', 'baby_001', RecordType.SLEEP, now - 3 * 60 * 60 * 1000, '妈妈');
    record3.endTime = now - 1.5 * 60 * 60 * 1000;
    
    return [record1, record2, record3];
  }

  async aboutToAppear() {
    await this.loadRecords();
    this.startRefreshTimer();
    this.startBreathAnimation();
  }

  aboutToDisappear() {
    this.stopRefreshTimer();
    this.stopBreathAnimation();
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

  startBreathAnimation() {
    if (this.breathTimer !== -1) clearInterval(this.breathTimer);
    let growing = true;
    this.breathTimer = setInterval(() => {
      if (growing) {
        this.fabScale = 1.1;
        this.fabOpacity = 0.5;
      } else {
        this.fabScale = 1.0;
        this.fabOpacity = 0.3;
      }
      growing = !growing;
    }, 1500);
  }

  stopBreathAnimation() {
    if (this.breathTimer !== -1) {
      clearInterval(this.breathTimer);
      this.breathTimer = -1;
    }
  }

  async loadRecords() {
    try {
      const recordRepo = RecordRepository.getInstance();
      this.records = await recordRepo.getRecordsByBabyId(this.currentBabyId);
      
      console.info('[DashboardPage] Loaded records:', this.records.length);
      
      // 如果没有记录（例如在预览器中），添加一些示例数据
      if (!this.records || this.records.length === 0) {
        console.info('[DashboardPage] No records found, using mock data for preview');
        const now = Date.now();
        
        // 模拟今天的各种记录
        const mockRecords: Record[] = [];
        
        // 1小时前 - 母乳喂养
        const record1 = new Record('mock_1', this.currentBabyId, RecordType.BREASTFEEDING, now - 60 * 60 * 1000, '妈妈');
        record1.endTime = now - 45 * 60 * 1000;
        mockRecords.push(record1);
        
        // 2小时前 - 换尿布
        const record2 = new Record('mock_2', this.currentBabyId, RecordType.DIAPER, now - 2 * 60 * 60 * 1000, '爸爸');
        record2.endTime = now - 2 * 60 * 60 * 1000;
        mockRecords.push(record2);
        
        // 3小时前 - 睡觉
        const record3 = new Record('mock_3', this.currentBabyId, RecordType.SLEEP, now - 3 * 60 * 60 * 1000, '妈妈');
        record3.endTime = now - 1.5 * 60 * 60 * 1000;
        mockRecords.push(record3);
        
        // 4小时前 - 瓶喂
        const record4 = new Record('mock_4', this.currentBabyId, RecordType.BOTTLE, now - 4 * 60 * 60 * 1000, '爸爸');
        record4.endTime = now - 4 * 60 * 60 * 1000;
        mockRecords.push(record4);
        
        // 5小时前 - 换尿布
        const record5 = new Record('mock_5', this.currentBabyId, RecordType.DIAPER, now - 5 * 60 * 60 * 1000, '妈妈');
        record5.endTime = now - 5 * 60 * 60 * 1000;
        mockRecords.push(record5);
        
        // 6小时前 - 母乳喂养
        const record6 = new Record('mock_6', this.currentBabyId, RecordType.BREASTFEEDING, now - 6 * 60 * 60 * 1000, '妈妈');
        record6.endTime = now - 5.75 * 60 * 60 * 1000;
        mockRecords.push(record6);
        
        // 7小时前 - 睡觉
        const record7 = new Record('mock_7', this.currentBabyId, RecordType.SLEEP, now - 7 * 60 * 60 * 1000, '妈妈');
        record7.endTime = now - 6 * 60 * 60 * 1000;
        mockRecords.push(record7);
        
        // 8小时前 - 换尿布
        const record8 = new Record('mock_8', this.currentBabyId, RecordType.DIAPER, now - 8 * 60 * 60 * 1000, '爸爸');
        record8.endTime = now - 8 * 60 * 60 * 1000;
        mockRecords.push(record8);
        
        this.records = mockRecords;
      }
    } catch (error) {
      console.error('[DashboardPage] Failed to load records:', JSON.stringify(error));
      
      // 出错时也使用假数据
      console.info('[DashboardPage] Error occurred, using mock data');
      const now = Date.now();
      this.records = [
        new Record('mock_1', this.currentBabyId, RecordType.BREASTFEEDING, now - 60 * 60 * 1000, '妈妈'),
        new Record('mock_2', this.currentBabyId, RecordType.DIAPER, now - 2 * 60 * 60 * 1000, '爸爸'),
        new Record('mock_3', this.currentBabyId, RecordType.SLEEP, now - 3 * 60 * 60 * 1000, '妈妈')
      ];
      this.records[0].endTime = now - 45 * 60 * 1000;
      this.records[1].endTime = now - 2 * 60 * 60 * 1000;
      this.records[2].endTime = now - 1.5 * 60 * 60 * 1000;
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

  @Builder QuickMenuSheet() {
    Column() {
      // 菜单标题
      Text('快速记录')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 8, bottom: 24 })
        .alignSelf(ItemAlign.Start)

      // 菜单项列表
      Column({ space: 12 }) {
        this.QuickMenuItem('母乳', $r('app.color.brand_peach'), () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/BreastfeedingPage' });
        })
        
        this.QuickMenuItem('瓶喂', $r('app.color.brand_mint'), () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/BottlePage' });
        })
        
        this.QuickMenuItem('换尿布', '#DCEDC1', () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/DiaperPage' });
        })
        
        this.QuickMenuItem('睡觉', '#FF8B94', () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/SleepPage' });
        })
        
        this.QuickMenuItem('喂药', '#FFA07A', () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/MedicinePage' });
        })
        
        this.QuickMenuItem('生长记录', '#87CEEB', () => {
          this.showQuickMenu = false;
          router.pushUrl({ url: 'pages/GrowthPage' });
        })
      }
      .width('100%')
      .margin({ bottom: 24 })
    }
    .width('100%')
    .padding({ left: 24, right: 24, bottom: 24 })
  }

  @Builder QuickMenuItem(title: string, color: ResourceColor | string, action: () => void) {
    Row() {
      // 颜色标识圆点
      Circle({ width: 8, height: 8 })
        .fill(color)
        .margin({ right: 16 })

      Text(title)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)

      Text('>')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.3)
    }
    .width('100%')
    .height(56)
    .padding({ left: 20, right: 20 })
    .backgroundColor($r('app.color.bg_layer'))
    .borderRadius(16)
    .onClick(action)
    .stateStyles({
      pressed: {
        .opacity(0.7)
      }
    })
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        // 沉浸式顶部 - 带渐变背景
        Column() {
          // 顶部状态栏占位
          Row().height(16)

          // 宝宝信息区域
          Column() {
            // 宝宝头像
            Stack() {
              Circle({ width: 64, height: 64 })
                .fill($r('app.color.brand_peach'))
                .opacity(0.2)
              
              Text('T')
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_peach'))
            }
            .margin({ bottom: 10 })

            // 宝宝名字
            Text('Tim')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 6 })

            // 成长天数标签
            Row() {
              Text('成长')
                .fontSize(11)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
              
              Text(' 60 ')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_peach'))
              
              Text('天')
                .fontSize(11)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
            }
            .padding({ left: 14, right: 14, top: 5, bottom: 5 })
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(20)
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
          }
          .width('100%')
          .padding({ top: 16, bottom: 18 })
        }
        .width('100%')
        .linearGradient({
          angle: 180,
          colors: [['#FFF3E0', 0.0], [$r('app.color.bg_layer'), 1.0]]
        })
        
        // Live View - 进行中的任务
        if (this.timerState.isActive) {
          Column() {
            Row() {
              Column() {
                Text('哺乳计时中')
                  .fontSize(12)
                  .fontColor($r('app.color.text_primary'))
                  .opacity(0.7)
                  .margin({ bottom: 4 })
                
                Text(`${this.getSideText()}  ${this.getElapsedTime()}`)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .fontFamily('Monospace')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('查看')
                .fontSize(14)
                .fontColor($r('app.color.brand_peach'))
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .backgroundColor($r('app.color.brand_peach'))
                .opacity(0.15)
                .borderRadius(16)
            }
            .width('100%')
            .padding(16)
          }
          .width('90%')
          .backgroundColor($r('app.color.card_layer'))
          .borderRadius(24)
          .margin({ bottom: 20 })
          .shadow({ radius: 8, color: '#20FFD3B6', offsetY: 4 })
          .border({ width: 2, color: $r('app.color.brand_peach'), style: BorderStyle.Solid })
          .onClick(() => {
            router.pushUrl({ url: 'pages/BreastfeedingPage' });
          })
          .animation({ 
            duration: 350,
            curve: Curve.Friction
          })
        }

        // 今日概览 - 固定不滚动
        Column() {
          Text('今日概览')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 })

          Row() {
            StatusCard({ title: '上次喂奶', timeAgo: '30m' })
            StatusCard({ title: '上次换尿布', timeAgo: '2h', isAlert: true })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M, bottom: 16 })

        // 今日动态 - 可滚动
        Column() {
          Text('今日动态')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 })
            .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
        }
        .width('100%')

        Scroll() {
          Column() {
            ForEach(this.records, (item: Record) => {
              TimelineItem({ record: item })
            }, (item: Record) => item.id)
          }
          .width('100%')
          .padding({ bottom: 100 })
        }
        .width('100%')
        .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        .align(Alignment.Top)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')

      // FAB
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('+')
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .opacity(this.fabOpacity)
      }
      .width(40)
      .height(40)
      .backgroundColor($r('app.color.brand_mint'))
      .margin({ right: 20, bottom: 20 })
      .shadow({ radius: 4, color: '#40A8E6CF', offsetY: 2 })
      .scale({ x: this.fabScale, y: this.fabScale })
      .animation({
        duration: 1500,
        curve: Curve.Smooth,
        iterations: 1
      })
      .onClick(() => {
        this.showQuickMenu = true;
      })
      .bindSheet($$this.showQuickMenu, this.QuickMenuSheet(), {
        height: SheetSize.FIT_CONTENT,
        backgroundColor: Color.Transparent,
        blurStyle: BlurStyle.Thick,
        showClose: false,
        dragBar: true,
        onDisappear: () => {
          this.showQuickMenu = false;
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
