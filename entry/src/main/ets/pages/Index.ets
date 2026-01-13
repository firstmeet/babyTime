import { DashboardPage } from './DashboardPage';
import { TrendsPage } from './TrendsPage';
import { FamilyPage } from './FamilyPage';
import { WikiPage } from './WikiPage';
import { ProfilePage } from './ProfilePage';
import { Constants } from '../common/Constants';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  private controller: TabsController = new TabsController();

  @Builder TabBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontColor(this.currentIndex === index ? $r('app.color.brand_peach') : '#999999')
        .fontSize(12)
        .margin({ top: 4 })
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
        TabContent() {
          DashboardPage()
        }.tabBar(this.TabBuilder('首页', 0))

        TabContent() {
          TrendsPage()
        }.tabBar(this.TabBuilder('趋势', 1))

        TabContent() {
          FamilyPage()
        }.tabBar(this.TabBuilder('家庭', 2))

        TabContent() {
          WikiPage()
        }.tabBar(this.TabBuilder('百科', 3))

        TabContent() {
          ProfilePage()
        }.tabBar(this.TabBuilder('我的', 4))
      }
      .scrollable(false)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
