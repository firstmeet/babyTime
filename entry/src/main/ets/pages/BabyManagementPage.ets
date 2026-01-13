import { Baby } from '../model/Types';
import { BabyRepository } from '../model/BabyRepository';
import { Constants } from '../common/Constants';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct BabyManagementPage {
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  @State babies: Baby[] = [];
  @State isLoading: boolean = true;

  async aboutToAppear() {
    await this.loadBabies();
  }

  async loadBabies() {
    try {
      this.isLoading = true;
      const babyRepo = BabyRepository.getInstance();
      this.babies = await babyRepo.getAllBabies();
      
      // 如果没有宝宝（预览器），添加默认数据
      if (this.babies.length === 0) {
        console.info('[BabyManagementPage] No babies found, using mock data');
        this.babies = [
          new Baby('baby_001', 'Tim', 'male', Date.now() - 60 * 24 * 60 * 60 * 1000, '#FFD3B6'),
          new Baby('baby_002', 'Anna', 'female', Date.now() - 30 * 24 * 60 * 60 * 1000, '#FF8B94')
        ];
      }
    } catch (error) {
      console.error('[BabyManagementPage] Failed to load babies:', JSON.stringify(error));
    } finally {
      this.isLoading = false;
    }
  }

  selectBaby(babyId: string) {
    this.currentBabyId = babyId;
    promptAction.showToast({ message: '已切换宝宝', duration: 2000 });
    router.back();
  }

  getMonthAge(birthDate: number): number {
    const diffTime = Date.now() - birthDate;
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24));
    return Math.floor(diffDays / 30);
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Text('<')
            .fontSize(24)
            .fontColor($r('app.color.text_primary'))
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.back();
        })

        Text('宝宝管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button({ type: ButtonType.Circle, stateEffect: true }) {
          Text('+')
            .fontSize(28)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          router.pushUrl({ url: 'pages/BabyEditPage' });
        })
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })

      if (this.isLoading) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width(60)
            .height(60)
            .color($r('app.color.brand_peach'))
          
          Text('加载中...')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
            .margin({ top: 16 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        // 宝宝列表
        Scroll() {
          Column() {
            ForEach(this.babies, (baby: Baby) => {
              this.BabyCard(baby)
            })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding({ top: 20, bottom: 100, left: 20, right: 20 })
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }

  @Builder BabyCard(baby: Baby) {
    Row() {
      // 头像
      Stack() {
        Circle({ width: 60, height: 60 })
          .fill(baby.themeColor)
          .opacity(0.2)
        
        Text(baby.name.substring(0, 1))
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(baby.themeColor)
      }
      .margin({ right: 16 })

      // 信息
      Column() {
        Text(baby.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 6 })
        
        Text(`${baby.gender === 'male' ? '男宝' : '女宝'} · ${this.getMonthAge(baby.birthDate)}个月`)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 当前宝宝标识
      if (baby.id === this.currentBabyId) {
        Text('当前')
          .fontSize(12)
          .fontColor($r('app.color.card_layer'))
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor($r('app.color.brand_mint'))
          .borderRadius(12)
      } else {
        Button('选择')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor($r('app.color.bg_layer'))
          .height(32)
          .borderRadius(16)
          .onClick(() => {
            this.selectBaby(baby.id);
          })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(24)
    .margin({ bottom: 16 })
    .shadow({ radius: 6, color: '#10000000', offsetY: 3 })
    .onClick(() => {
      router.pushUrl({ 
        url: 'pages/BabyEditPage',
        params: { babyId: baby.id }
      });
    })
  }
}
