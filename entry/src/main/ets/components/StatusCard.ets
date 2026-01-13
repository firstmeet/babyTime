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
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.6)
        .margin({ bottom: 8 })
      
      Text(this.timeAgo)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.isAlert ? $r('app.color.status_alert') : $r('app.color.text_primary'))
    }
    .width('48%')
    .padding({ top: 20, bottom: 20, left: 16, right: 16 })
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(24)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .shadow({ radius: 6, color: '#10000000', offsetY: 3 })
    .animation({ 
      duration: 350,
      curve: Curve.Friction
    })
  }
}
