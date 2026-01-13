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
  @StorageLink('isDrawerOpen') isDrawerOpen: boolean = false;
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

  @Builder DrawerContent() {
    Column() {
      Text('Switch Baby')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 60, bottom: 20 })
      
      Row() {
        Circle({ width: 40, height: 40 }).fill($r('app.color.brand_peach'))
        Text('Tim').fontSize(16).margin({ left: Constants.PADDING_M }).fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .padding(Constants.PADDING_M)
      .backgroundColor('#FFF3E0')
      .borderRadius(Constants.BORDER_RADIUS_S)
      .onClick(() => {
        this.isDrawerOpen = false;
      })

      Row() {
        Circle({ width: 40, height: 40 }).fill($r('app.color.brand_mint'))
        Text('Anna').fontSize(16).margin({ left: Constants.PADDING_M }).fontColor($r('app.color.text_primary'))
      }
      .width('100%')
      .padding(Constants.PADDING_M)
      .onClick(() => {
        this.isDrawerOpen = false;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.card_layer'))
    .padding(20)
  }

  build() {
    SideBarContainer(SideBarContainerType.Overlay) {
      this.DrawerContent()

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
    .showSideBar(this.isDrawerOpen)
    .sideBarWidth(280)
    .minSideBarWidth(200)
    .maxSideBarWidth(300)
    .onChange((value: boolean) => {
      this.isDrawerOpen = value;
    })
  }
}
