import { Constants } from '../common/Constants';

@Component
export struct StatusCard {
  @Prop title: string;
  @Prop timeAgo: string; // e.g. "2h 30m"
  @Prop isAlert: boolean = false;
  
  build() {
    Column() {
      Text(this.title)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.6)
      
      Text(this.timeAgo)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: Constants.PADDING_S })
    }
    .width('45%')
    .height(100)
    .backgroundColor(this.isAlert ? $r('app.color.status_caution') : $r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_M)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })
    .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
  }
}
