import { Record, RecordType } from '../model/Types';
import { Constants } from '../common/Constants';

@Component
export struct TimelineItem {
  @ObjectLink record: Record;

  build() {
    Row() {
      // Time Column
      Column() {
        Text(this.formatTime(this.record.startTime))
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.7)
      }
      .width(50)
      .alignItems(HorizontalAlign.End)
      .margin({ right: 12 })

      // Content Column
      Row() {
        // 类型图标/颜色条
        Column()
          .width(4)
          .height(40)
          .backgroundColor(this.getRecordColor(this.record.type))
          .borderRadius(2)
          .margin({ right: 12 })

        Column() {
          Row() {
            Text(this.getRecordTitle(this.record.type))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)
            
            if (this.record.endTime && this.record.endTime > this.record.startTime) {
              Text(this.getDuration())
                .fontSize(12)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.5)
            }
          }
          .width('100%')
          .margin({ bottom: 6 })
          
          Text(`记录人: ${this.record.createdBy}`)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.5)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .layoutWeight(1)
      .padding({ top: 16, bottom: 16, left: 12, right: 16 })
      .backgroundColor($r('app.color.card_layer'))
      .borderRadius(16)
      .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
    }
    .margin({ bottom: 12 })
  }

  private formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
  }

  private getRecordTitle(type: RecordType): string {
    switch (type) {
      case RecordType.BREASTFEEDING: return '母乳喂养';
      case RecordType.BOTTLE: return '瓶喂';
      case RecordType.DIAPER: return '换尿布';
      case RecordType.SLEEP: return '睡觉';
      case RecordType.MEDICINE: return '喂药';
      case RecordType.GROWTH: return '生长记录';
      default: return '记录';
    }
  }

  private getRecordColor(type: RecordType): string {
    switch (type) {
      case RecordType.BREASTFEEDING: return '#FFD3B6'; // 桃色
      case RecordType.BOTTLE: return '#A8E6CF'; // 绿色
      case RecordType.DIAPER: return '#DCEDC1'; // 青色
      case RecordType.SLEEP: return '#FF8B94'; // 粉色
      case RecordType.MEDICINE: return '#FFA07A'; // 橙色
      case RecordType.GROWTH: return '#87CEEB'; // 天蓝色
      default: return '#E0E0E0'; // 灰色
    }
  }

  private getDuration(): string {
    if (!this.record.endTime) return '';
    
    const durationMs = this.record.endTime - this.record.startTime;
    const hours = Math.floor(durationMs / (1000 * 60 * 60));
    const minutes = Math.floor((durationMs % (1000 * 60 * 60)) / (1000 * 60));
    
    if (hours > 0) {
      return `${hours}小时${minutes}分`;
    } else if (minutes > 0) {
      return `${minutes}分钟`;
    } else {
      return '';
    }
  }
}
