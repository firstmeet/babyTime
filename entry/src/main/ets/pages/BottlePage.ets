import router from '@ohos.router';
import { BottleRecord } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct BottlePage {
  @State amount: number = 120; // ml
  @State formulaBrand: string = '';
  @State showBrandInput: boolean = false;

  async saveRecord() {
    try {
      const currentBabyId = AppStorage.get<string>('currentBabyId') || 'baby_001';
      const recordRepo = RecordRepository.getInstance();

      // 数据验证
      if (!recordRepo.validateBottleAmount(this.amount)) {
        // 弹出确认对话框
        promptAction.showDialog({
          title: '数据异常',
          message: `奶量 ${this.amount}ml 超过了正常范围（500ml），确定要保存吗？`,
          buttons: [
            { text: '取消', color: '#999999' },
            { text: '确定', color: $r('app.color.brand_peach') }
          ]
        }).then((data) => {
          if (data.index === 1) {
            this.performSave(currentBabyId, recordRepo);
          }
        });
        return;
      }

      await this.performSave(currentBabyId, recordRepo);
    } catch (error) {
      console.error('[BottlePage] Failed to save record:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  async performSave(babyId: string, recordRepo: RecordRepository) {
    const record = new BottleRecord(
      util.generateRandomUUID(true),
      babyId,
      Date.now(),
      'User',
      this.amount
    );

    if (this.formulaBrand.trim() !== '') {
      record.formulaBrand = this.formulaBrand.trim();
    }

    await recordRepo.insertRecord(record);
    promptAction.showToast({ message: '瓶喂记录已保存', duration: 2000 });
    router.back();
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
        
        Text('瓶喂记录')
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
        // Bottle Icon Placeholder with liquid level
        Column() {
          // Simplified bottle representation
          Stack({ alignContent: Alignment.Bottom }) {
            Column()
              .width(100)
              .height(200)
              .borderRadius(Constants.BORDER_RADIUS_M)
              .border({ width: 3, color: $r('app.color.text_primary') })
            
            Column()
              .width(94)
              .height(this.amount / 3) // Visual mapping: 300ml = 100px height
              .backgroundColor($r('app.color.brand_peach'))
              .opacity(0.6)
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 3 })
              .animation({ duration: 300, curve: Curve.EaseOut })
          }
          .width(100)
          .height(200)
          .margin({ top: 40, bottom: 20 })
        }

        // Amount Display
        Text(`${this.amount} ml`)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ bottom: 20 })

        // Slider
        Row() {
          Text('0')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
          
          Slider({
            value: this.amount,
            min: 0,
            max: 300,
            step: 10,
            style: SliderStyle.OutSet
          })
            .blockColor($r('app.color.brand_peach'))
            .trackColor($r('app.color.bg_layer'))
            .selectedColor($r('app.color.brand_peach'))
            .layoutWeight(1)
            .margin({ left: 12, right: 12 })
            .onChange((value: number) => {
              this.amount = Math.round(value);
            })
          
          Text('300')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
        }
        .width('85%')
        .margin({ bottom: 30 })

        // Quick Select Buttons
        Row() {
          Button('60ml')
            .onClick(() => this.amount = 60)
            .backgroundColor($r('app.color.bg_layer'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(14)
            .height(40)

          Button('90ml')
            .onClick(() => this.amount = 90)
            .backgroundColor($r('app.color.bg_layer'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(14)
            .height(40)
            .margin({ left: 12 })

          Button('120ml')
            .onClick(() => this.amount = 120)
            .backgroundColor($r('app.color.brand_peach'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(14)
            .height(40)
            .margin({ left: 12 })

          Button('180ml')
            .onClick(() => this.amount = 180)
            .backgroundColor($r('app.color.bg_layer'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(14)
            .height(40)
            .margin({ left: 12 })
        }
        .margin({ bottom: 20 })

        // Formula Brand (Optional)
        Row() {
          Checkbox()
            .select(this.showBrandInput)
            .onChange((value: boolean) => {
              this.showBrandInput = value;
            })
          
          Text('记录奶粉品牌')
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 8 })
        }
        .margin({ bottom: 12 })

        if (this.showBrandInput) {
          TextInput({ placeholder: '输入奶粉品牌', text: this.formulaBrand })
            .onChange((value: string) => {
              this.formulaBrand = value;
            })
            .width('85%')
            .margin({ bottom: 20 })
            .borderRadius(Constants.BORDER_RADIUS_S)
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
          .margin({ top: 20 })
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
