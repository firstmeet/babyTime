import router from '@ohos.router';
import { Record, RecordType } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import { ReminderManager, MedicineReminder } from '../common/ReminderManager';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct MedicinePage {
  @State medicineName: string = '';
  @State dosage: string = '';
  @State note: string = '';
  @State setReminder: boolean = false;
  @State intervalHours: number = 6; // 默认6小时

  async saveRecord() {
    try {
      if (this.medicineName.trim() === '') {
        promptAction.showToast({ message: '请输入药品名称', duration: 2000 });
        return;
      }

      if (this.dosage.trim() === '') {
        promptAction.showToast({ message: '请输入剂量', duration: 2000 });
        return;
      }

      const currentBabyId = AppStorage.get<string>('currentBabyId') || 'baby_001';
      const recordRepo = RecordRepository.getInstance();

      const record = new Record(
        util.generateRandomUUID(true),
        currentBabyId,
        RecordType.MEDICINE,
        Date.now(),
        'User'
      );
      
      record.note = `${this.medicineName} - ${this.dosage}${this.note ? '\n' + this.note : ''}`;

      await recordRepo.insertRecord(record);

      // 如果设置了提醒，创建提醒
      if (this.setReminder) {
        await this.createReminder();
      }

      promptAction.showToast({ message: '喂药记录已保存', duration: 2000 });
      router.back();
    } catch (error) {
      console.error('[MedicinePage] Failed to save record:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  async createReminder() {
    try {
      const reminderManager = ReminderManager.getInstance();
      
      // 检查通知权限
      const isEnabled = await reminderManager.isNotificationEnabled();
      if (!isEnabled) {
        // 请求权限
        const granted = await reminderManager.requestNotificationPermission();
        if (!granted) {
          promptAction.showToast({ 
            message: '需要通知权限才能设置提醒', 
            duration: 2000 
          });
          return;
        }
      }

      const nextReminderTime = Date.now() + this.intervalHours * 60 * 60 * 1000;

      const reminder: MedicineReminder = {
        id: util.generateRandomUUID(true),
        medicineName: this.medicineName,
        dosage: this.dosage,
        intervalHours: this.intervalHours,
        nextReminderTime: nextReminderTime
      };

      const reminderId = await reminderManager.createMedicineReminder(reminder);
      console.info('[MedicinePage] Reminder created with ID:', reminderId);
      
      promptAction.showToast({ 
        message: `已设置${this.intervalHours}小时后提醒`, 
        duration: 2000 
      });
    } catch (error) {
      console.error('[MedicinePage] Failed to create reminder:', JSON.stringify(error));
      promptAction.showToast({ 
        message: '提醒设置失败，但记录已保存', 
        duration: 2000 
      });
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
        
        Text('喂药记录')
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
      Scroll() {
        Column() {
          // Medicine Icon
          Column() {
            Text('💊')
              .fontSize(80)
              .margin({ top: 40, bottom: 30 })
          }

          // Medicine Name
          Column() {
            Text('药品名称 *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({ placeholder: '例如：布洛芬', text: this.medicineName })
              .onChange((value: string) => {
                this.medicineName = value;
              })
              .width('100%')
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 20 })
          }
          .width('85%')

          // Dosage
          Column() {
            Text('剂量 *')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({ placeholder: '例如：2.5ml 或 半包', text: this.dosage })
              .onChange((value: string) => {
                this.dosage = value;
              })
              .width('100%')
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 20 })
          }
          .width('85%')

          // Set Reminder
          Row() {
            Checkbox()
              .select(this.setReminder)
              .onChange((value: boolean) => {
                this.setReminder = value;
              })
            
            Text('设置提醒')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .margin({ left: 8 })
          }
          .width('85%')
          .justifyContent(FlexAlign.Start)
          .margin({ bottom: 20 })

          // Interval Selection (only when reminder is enabled)
          if (this.setReminder) {
            Column() {
              Text('间隔时间')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              Row() {
                Button('4小时')
                  .onClick(() => this.intervalHours = 4)
                  .backgroundColor(this.intervalHours === 4 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .fontSize(14)
                  .height(40)

                Button('6小时')
                  .onClick(() => this.intervalHours = 6)
                  .backgroundColor(this.intervalHours === 6 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .fontSize(14)
                  .height(40)
                  .margin({ left: 12 })

                Button('8小时')
                  .onClick(() => this.intervalHours = 8)
                  .backgroundColor(this.intervalHours === 8 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .fontSize(14)
                  .height(40)
                  .margin({ left: 12 })

                Button('12小时')
                  .onClick(() => this.intervalHours = 12)
                  .backgroundColor(this.intervalHours === 12 ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .fontSize(14)
                  .height(40)
                  .margin({ left: 12 })
              }
            }
            .width('85%')
            .margin({ bottom: 20 })
          }

          // Note
          Column() {
            Text('备注（可选）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextArea({ placeholder: '记录用药情况、注意事项等', text: this.note })
              .onChange((value: string) => {
                this.note = value;
              })
              .width('100%')
              .height(100)
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 30 })
          }
          .width('85%')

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
            .margin({ bottom: 40 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
