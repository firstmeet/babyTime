import router from '@ohos.router';
import { DiaperRecord } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

/**
 * 颜色选项接口
 */
interface ColorOption {
  color: string;
  name: string;
}

@Entry
@Component
export struct DiaperPage {
  @State selectedType: 'pee' | 'poop' | 'mixed' = 'pee';
  @State selectedColor: string = '#FFD700'; // Yellow
  @State selectedTexture: 'watery' | 'pasty' | 'hard' = 'pasty';

  async saveRecord() {
    try {
      const currentBabyId = AppStorage.get<string>('currentBabyId') || 'baby_001';
      const recordRepo = RecordRepository.getInstance();

      const record = new DiaperRecord(
        util.generateRandomUUID(true),
        currentBabyId,
        Date.now(),
        'User',
        this.selectedType
      );

      // Only save color/texture if poop is involved
      if (this.selectedType === 'poop' || this.selectedType === 'mixed') {
        record.color = this.selectedColor;
        record.texture = this.selectedTexture;
      }

      await recordRepo.insertRecord(record);
      promptAction.showToast({ message: '尿布记录已保存', duration: 2000 });
      router.back();
    } catch (error) {
      console.error('[DiaperPage] Failed to save record:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
        
        Text('换尿布')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .margin({ right: 40 })
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      .backgroundColor($r('app.color.card_layer'))
      .shadow({ radius: 2, color: '#10000000', offsetY: 1 })

      // Content
      Column() {
        // Type Selection
        Text('类型')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .alignSelf(ItemAlign.Start)
          .margin({ top: 20, bottom: 16 })

        Row() {
          // Pee
          Column() {
            Circle({ width: 60, height: 60 })
              .fill('#E3F2FD')
              .border({ 
                width: this.selectedType === 'pee' ? 3 : 0, 
                color: $r('app.color.brand_peach') 
              })
            Text('小便')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 8 })
          }
          .onClick(() => this.selectedType = 'pee')
          .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })

          // Poop
          Column() {
            Circle({ width: 60, height: 60 })
              .fill('#FFF3E0')
              .border({ 
                width: this.selectedType === 'poop' ? 3 : 0, 
                color: $r('app.color.brand_peach') 
              })
            Text('大便')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 8 })
          }
          .onClick(() => this.selectedType = 'poop')
          .margin({ left: 30 })
          .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })

          // Mixed
          Column() {
            Circle({ width: 60, height: 60 })
              .fill('#FFECB3')
              .border({ 
                width: this.selectedType === 'mixed' ? 3 : 0, 
                color: $r('app.color.brand_peach') 
              })
            Text('混合')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 8 })
          }
          .onClick(() => this.selectedType = 'mixed')
          .margin({ left: 30 })
          .animation({ duration: Constants.ANIMATION_DURATION_NORMAL })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
        .margin({ bottom: 30 })

        // Color Selection (for poop/mixed)
        if (this.selectedType === 'poop' || this.selectedType === 'mixed') {
          Text('颜色')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 })

          Row() {
            ForEach([
              { color: '#8B4513', name: '棕色' } as ColorOption,
              { color: '#FFD700', name: '黄色' } as ColorOption,
              { color: '#90EE90', name: '绿色' } as ColorOption,
              { color: '#000000', name: '黑色' } as ColorOption
            ], (item: ColorOption) => {
              Column() {
                Circle({ width: 50, height: 50 })
                  .fill(item.color)
                  .border({ 
                    width: this.selectedColor === item.color ? 3 : 0, 
                    color: $r('app.color.brand_peach') 
                  })
                Text(item.name)
                  .fontSize(12)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ top: 8 })
              }
              .onClick(() => this.selectedColor = item.color)
              .margin({ left: 8, right: 8 })
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
          .margin({ bottom: 30 })

          // Texture Selection
          Text('性状')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 16 })

          Row() {
            Button('稀')
              .onClick(() => this.selectedTexture = 'watery')
              .backgroundColor(this.selectedTexture === 'watery' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .width(90)
              .height(50)

            Button('糊状')
              .onClick(() => this.selectedTexture = 'pasty')
              .backgroundColor(this.selectedTexture === 'pasty' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .width(90)
              .height(50)
              .margin({ left: 12 })

            Button('硬')
              .onClick(() => this.selectedTexture = 'hard')
              .backgroundColor(this.selectedTexture === 'hard' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
              .fontColor($r('app.color.text_primary'))
              .width(90)
              .height(50)
              .margin({ left: 12 })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
          .margin({ bottom: 30 })
        }

        // Save Button
        Button('保存')
          .onClick(() => {
            this.saveRecord();
          })
          .width('85%')
          .height(50)
          .backgroundColor($r('app.color.brand_mint'))
          .fontColor($r('app.color.text_primary'))
          .fontSize(18)
          .margin({ top: 40 })
      }
      .width('100%')
      .layoutWeight(1)
      .padding(Constants.PADDING_L)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
