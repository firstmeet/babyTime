import { Record, RecordType, BreastfeedingRecord, BottleRecord } from '../model/Types';
import { RecordRepository } from '../model/RecordRepository';
import { Constants } from '../common/Constants';

interface StatisticsData {
  totalFeedings: number;
  totalBottles: number;
  totalDiapers: number;
  totalSleeps: number;
  avgFeedingDuration: number; // 秒
  avgBottleAmount: number; // ml
  avgSleepDuration: number; // 小时
}

@Component
export struct TrendsPage {
  @State @Watch('onPeriodChange') selectedPeriod: number = 7; // 默认7天
  @State records: Record[] = [];
  @State statistics: StatisticsData = {
    totalFeedings: 0,
    totalBottles: 0,
    totalDiapers: 0,
    totalSleeps: 0,
    avgFeedingDuration: 0,
    avgBottleAmount: 0,
    avgSleepDuration: 0
  };
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';

  async aboutToAppear() {
    await this.loadData();
  }

  async onPeriodChange() {
    await this.loadData();
  }

  async loadData() {
    try {
      const recordRepo = RecordRepository.getInstance();
      const allRecords = await recordRepo.getRecordsByBabyId(this.currentBabyId);
      
      // 过滤指定时间段的记录
      const startTime = Date.now() - this.selectedPeriod * 24 * 60 * 60 * 1000;
      this.records = allRecords.filter(r => r.startTime >= startTime);
      
      this.calculateStatistics();
    } catch (error) {
      console.error('[TrendsPage] Failed to load data:', JSON.stringify(error));
    }
  }

  calculateStatistics() {
    let feedingCount = 0;
    let totalFeedingDuration = 0;
    let bottleCount = 0;
    let totalBottleAmount = 0;
    let diaperCount = 0;
    let sleepCount = 0;
    let totalSleepDuration = 0;

    this.records.forEach(record => {
      switch (record.type) {
        case RecordType.BREASTFEEDING:
          feedingCount++;
          if (record instanceof BreastfeedingRecord) {
            totalFeedingDuration += record.duration;
          }
          break;
        case RecordType.BOTTLE:
          bottleCount++;
          if (record instanceof BottleRecord) {
            totalBottleAmount += record.amount;
          }
          break;
        case RecordType.DIAPER:
          diaperCount++;
          break;
        case RecordType.SLEEP:
          sleepCount++;
          if (record.endTime) {
            totalSleepDuration += (record.endTime - record.startTime) / 1000 / 60 / 60; // 转小时
          }
          break;
      }
    });

    this.statistics = {
      totalFeedings: feedingCount,
      totalBottles: bottleCount,
      totalDiapers: diaperCount,
      totalSleeps: sleepCount,
      avgFeedingDuration: feedingCount > 0 ? Math.round(totalFeedingDuration / feedingCount) : 0,
      avgBottleAmount: bottleCount > 0 ? Math.round(totalBottleAmount / bottleCount) : 0,
      avgSleepDuration: sleepCount > 0 ? parseFloat((totalSleepDuration / sleepCount).toFixed(1)) : 0
    };
  }

  @Builder StatCard(title: string, value: string, unit: string, color: ResourceStr) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.6)
        .margin({ bottom: 8 })

      Row() {
        Text(value)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(color)
        
        Text(unit)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .margin({ left: 4, top: 12 })
      }
    }
    .width('45%')
    .height(120)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_M)
    .justifyContent(FlexAlign.Center)
    .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('数据趋势')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      .justifyContent(FlexAlign.Start)

      Scroll() {
        Column() {
          // Period Selector
          Row() {
            Button('今日')
              .onClick(() => this.selectedPeriod = 1)
              .backgroundColor(this.selectedPeriod === 1 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)

            Button('7天')
              .onClick(() => this.selectedPeriod = 7)
              .backgroundColor(this.selectedPeriod === 7 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)
              .margin({ left: 12 })

            Button('30天')
              .onClick(() => this.selectedPeriod = 30)
              .backgroundColor(this.selectedPeriod === 30 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)
              .margin({ left: 12 })
          }
          .width('100%')
          .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M, bottom: Constants.PADDING_M })

          // Statistics Cards
          Column() {
            // Row 1: Feeding Stats
            Text('喂养统计')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Row() {
              this.StatCard('喂奶次数', `${this.statistics.totalFeedings}`, '次', $r('app.color.brand_peach'))
              this.StatCard('平均时长', `${Math.floor(this.statistics.avgFeedingDuration / 60)}`, '分钟', $r('app.color.brand_peach'))
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 16 })

            Row() {
              this.StatCard('瓶喂次数', `${this.statistics.totalBottles}`, '次', $r('app.color.brand_mint'))
              this.StatCard('平均奶量', `${this.statistics.avgBottleAmount}`, 'ml', $r('app.color.brand_mint'))
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 24 })

            // Row 2: Other Stats
            Text('其他统计')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            Row() {
              this.StatCard('换尿布', `${this.statistics.totalDiapers}`, '次', $r('app.color.status_caution'))
              this.StatCard('睡眠次数', `${this.statistics.totalSleeps}`, '次', $r('app.color.status_safe'))
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 16 })

            Row() {
              this.StatCard('平均睡眠', `${this.statistics.avgSleepDuration}`, '小时', $r('app.color.status_safe'))
              this.StatCard('总记录', `${this.records.length}`, '条', $r('app.color.text_primary'))
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 24 })

            // Placeholder for Charts
            Column() {
              Text('📊')
                .fontSize(48)
                .margin({ bottom: 12 })
              
              Text('图表功能开发中...')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.6)
              
              Text('将展示：奶量曲线、睡眠时长、生长曲线等')
                .fontSize(12)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.4)
                .margin({ top: 8 })
            }
            .width('100%')
            .height(200)
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(Constants.BORDER_RADIUS_M)
            .justifyContent(FlexAlign.Center)
            .margin({ bottom: 40 })
          }
          .width('100%')
          .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
