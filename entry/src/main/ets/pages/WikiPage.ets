import { Constants } from '../common/Constants';
import { Vaccine, VaccineManager } from '../common/VaccineManager';
import { common } from '@kit.AbilityKit';
import promptAction from '@ohos.promptAction';

@Component
export struct WikiPage {
  @State vaccines: Vaccine[] = [];
  @State selectedCategory: 'all' | 'required' | 'optional' = 'all';
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  private vaccineManager: VaccineManager = VaccineManager.getInstance();

  async aboutToAppear() {
    await this.initVaccineManager();
    await this.loadVaccines();
  }

  async initVaccineManager() {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      await this.vaccineManager.init(context);
    } catch (error) {
      console.error('[WikiPage] Failed to init vaccine manager:', JSON.stringify(error));
    }
  }

  async loadVaccines() {
    try {
      this.vaccines = await this.vaccineManager.getAllVaccines(this.currentBabyId);
    } catch (error) {
      console.error('[WikiPage] Failed to load vaccines:', JSON.stringify(error));
    }
  }

  async updateVaccineStatus(vaccine: Vaccine, isDone: boolean) {
    try {
      await this.vaccineManager.updateVaccineStatus(
        this.currentBabyId,
        vaccine.id,
        isDone,
        isDone ? Date.now() : undefined
      );

      vaccine.isDone = isDone;
      vaccine.doneDate = isDone ? Date.now() : undefined;

      promptAction.showToast({
        message: isDone ? '已标记为已接种' : '已取消标记',
        duration: 1500
      });
    } catch (error) {
      console.error('[WikiPage] Failed to update vaccine status:', JSON.stringify(error));
      promptAction.showToast({ message: '操作失败', duration: 2000 });
    }
  }

  getFilteredVaccines(): Vaccine[] {
    if (this.selectedCategory === 'all') {
      return this.vaccines;
    }
    return this.vaccines.filter(v => v.category === this.selectedCategory);
  }

  @Builder VaccineCard(vaccine: Vaccine) {
    Row() {
      Column() {
        Row() {
          Text(vaccine.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          if (vaccine.category === 'optional') {
            Text('自费')
              .fontSize(10)
              .fontColor($r('app.color.status_caution'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('#FFF8E1')
              .borderRadius(4)
              .margin({ right: 8 })
          }

          if (vaccine.isDone) {
            Text('✓')
              .fontSize(20)
              .fontColor($r('app.color.brand_mint'))
          }
        }
        .width('100%')
        .margin({ bottom: 4 })

        Text(vaccine.description)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .margin({ bottom: 8 })

        Row() {
          Text(`建议月龄：${vaccine.monthAge}月`)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.5)

          if (vaccine.doses > 1) {
            Text(` | 共${vaccine.doses}剂次`)
              .fontSize(12)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.5)
          }
        }

        if (vaccine.isDone && vaccine.doneDate) {
          Text(`已接种：${this.formatDate(vaccine.doneDate)}`)
            .fontSize(12)
            .fontColor($r('app.color.brand_mint'))
            .margin({ top: 4 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      Checkbox()
        .select(vaccine.isDone)
        .onChange((value: boolean) => {
          this.updateVaccineStatus(vaccine, value);
        })
    }
    .width('100%')
    .padding(Constants.PADDING_M)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_S)
    .shadow({ radius: 2, color: '#10000000', offsetY: 1 })
    .margin({ bottom: 12 })
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('育儿百科 / 疫苗助手')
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
          // Progress Summary
          Column() {
            Row() {
              Text('💉')
                .fontSize(40)
                .margin({ right: 16 })

              Column() {
                Text(`已接种 ${this.vaccineManager.getProgress(this.vaccines).done}/${this.vaccineManager.getProgress(this.vaccines).total}`)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))

                Progress({
                  value: this.vaccineManager.getProgress(this.vaccines).done,
                  total: this.vaccineManager.getProgress(this.vaccines).total,
                  type: ProgressType.Linear
                })
                .width('100%')
                .height(8)
                .color($r('app.color.brand_mint'))
                .margin({ top: 8 })

                Text(`完成度 ${this.vaccineManager.getProgress(this.vaccines).percentage}%`)
                  .fontSize(12)
                  .fontColor($r('app.color.text_primary'))
                  .opacity(0.6)
                  .margin({ top: 4 })
              }
              .layoutWeight(1)
            }
          }
          .width('100%')
          .padding(Constants.PADDING_M)
          .backgroundColor($r('app.color.card_layer'))
          .borderRadius(Constants.BORDER_RADIUS_M)
          .margin({ bottom: 20 })

          // Category Filter
          Row() {
            Button('全部')
              .onClick(() => this.selectedCategory = 'all')
              .backgroundColor(this.selectedCategory === 'all' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)

            Button('必须接种')
              .onClick(() => this.selectedCategory = 'required')
              .backgroundColor(this.selectedCategory === 'required' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)
              .margin({ left: 12 })

            Button('自费疫苗')
              .onClick(() => this.selectedCategory = 'optional')
              .backgroundColor(this.selectedCategory === 'optional' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(14)
              .height(36)
              .margin({ left: 12 })
          }
          .width('100%')
          .margin({ bottom: 16 })

          // Vaccine List
          Text(`疫苗清单 (${this.getFilteredVaccines().length}项)`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 12 })

          ForEach(this.getFilteredVaccines(), (vaccine: Vaccine) => {
            this.VaccineCard(vaccine)
          })

          // Tips
          Column() {
            Text('💡 温馨提示')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Text('• 以上为国家免疫规划疫苗建议时间')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)

            Text('• 具体接种时间请咨询当地接种单位')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)

            Text('• 部分自费疫苗可根据需要选择接种')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)
          }
          .width('100%')
          .padding(Constants.PADDING_M)
          .backgroundColor('#FFF8E1')
          .borderRadius(Constants.BORDER_RADIUS_S)
          .margin({ top: 20, bottom: 40 })
        }
        .width('100%')
        .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
