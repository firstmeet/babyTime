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
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
      }
      .width(60)
      .alignItems(HorizontalAlign.End)
      .margin({ right: Constants.PADDING_M })

      // Content Column
      Column() {
        Text(this.getRecordTitle(this.record.type))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        
        Text(`Recorded by ${this.record.createdBy}`)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .padding(Constants.PADDING_M)
      .backgroundColor($r('app.color.card_layer'))
      .borderRadius(Constants.BORDER_RADIUS_S)
      .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
    }
    .width('100%')
    .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M, top: Constants.PADDING_S, bottom: Constants.PADDING_S })
  }

  private formatTime(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
  }

  private getRecordTitle(type: RecordType): string {
    switch (type) {
      case RecordType.BREASTFEEDING: return '喂奶';
      case RecordType.BOTTLE: return '瓶喂';
      case RecordType.DIAPER: return '换尿布';
      case RecordType.SLEEP: return '睡觉';
      default: return '记录';
    }
  }
}
