import router from '@ohos.router';
import { Record, RecordType, Baby } from '../model/Types';
import { Constants } from '../common/Constants';
import { RecordRepository } from '../model/RecordRepository';
import { BabyRepository } from '../model/BabyRepository';
import { GrowthRecord, GrowthStandard, GrowthRange } from '../model/GrowthData';
import { Utils } from '../common/Utils';
import util from '@ohos.util';
import promptAction from '@ohos.promptAction';

@Entry
@Component
export struct GrowthPage {
  @State viewMode: 'add' | 'history' = 'add';
  @State weight: string = '';
  @State heightValue: string = '';
  @State headCircumference: string = '';
  @State note: string = '';
  @State historyRecords: GrowthRecord[] = [];
  @State baby: Baby | null = null;
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';

  async aboutToAppear() {
    await this.loadBabyInfo();
    await this.loadHistory();
  }

  async loadBabyInfo() {
    try {
      const babyRepo = BabyRepository.getInstance();
      this.baby = await babyRepo.getBabyById(this.currentBabyId);
    } catch (error) {
      console.error('[GrowthPage] Failed to load baby info:', JSON.stringify(error));
    }
  }

  async loadHistory() {
    try {
      const recordRepo = RecordRepository.getInstance();
      const allRecords = await recordRepo.getRecordsByBabyId(this.currentBabyId);
      
      // 过滤并解析生长记录
      const growthRecords = allRecords
        .filter(r => r.type === RecordType.GROWTH)
        .map(r => GrowthRecord.parseFromRecord(r))
        .filter(r => r !== null) as GrowthRecord[];
      
      this.historyRecords = growthRecords;
    } catch (error) {
      console.error('[GrowthPage] Failed to load history:', JSON.stringify(error));
    }
  }

  async saveRecord() {
    try {
      if (!this.weight && !this.heightValue && !this.headCircumference) {
        promptAction.showToast({ message: '请至少填写一项数据', duration: 2000 });
        return;
      }

      // 数据验证
      if (this.baby) {
        const monthAge = Utils.getMonthAge(this.baby.birthDate);
        
        if (this.weight && !Utils.validateGrowthData('weight', parseFloat(this.weight), monthAge)) {
          promptAction.showToast({ message: '体重数据似乎不合理，请检查', duration: 2000 });
          return;
        }
        if (this.heightValue && !Utils.validateGrowthData('height', parseFloat(this.heightValue), monthAge)) {
          promptAction.showToast({ message: '身高数据似乎不合理，请检查', duration: 2000 });
          return;
        }
        if (this.headCircumference && !Utils.validateGrowthData('head', parseFloat(this.headCircumference), monthAge)) {
          promptAction.showToast({ message: '头围数据似乎不合理，请检查', duration: 2000 });
          return;
        }
      }

      const recordRepo = RecordRepository.getInstance();

      const record = new GrowthRecord(
        util.generateRandomUUID(true),
        this.currentBabyId,
        Date.now(),
        'User'
      );

      // 构建 note 字段存储生长数据
      let noteData: string[] = [];
      if (this.weight) {
        record.weight = parseFloat(this.weight);
        noteData.push(`体重:${this.weight}kg`);
      }
      if (this.heightValue) {
        record.height = parseFloat(this.heightValue);
        noteData.push(`身高:${this.heightValue}cm`);
      }
      if (this.headCircumference) {
        record.headCircumference = parseFloat(this.headCircumference);
        noteData.push(`头围:${this.headCircumference}cm`);
      }
      if (this.note.trim()) {
        noteData.push(this.note.trim());
      }

      record.note = noteData.join(' | ');

      await recordRepo.insertRecord(record);

      promptAction.showToast({ message: '生长记录已保存', duration: 2000 });
      
      // 清空输入并切换到历史视图
      this.weight = '';
      this.heightValue = '';
      this.headCircumference = '';
      this.note = '';
      await this.loadHistory();
      this.viewMode = 'history';
    } catch (error) {
      console.error('[GrowthPage] Failed to save record:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  @Builder HistoryRecordCard(record: GrowthRecord) {
    Column() {
      Row() {
        Text(Utils.formatDate(record.startTime))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        Text(Utils.getTimeDiff(record.startTime))
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.5)
      }
      .width('100%')
      .margin({ bottom: 12 })

      // 数据展示
      if (record.weight || record.height || record.headCircumference) {
        Row() {
          if (record.weight) {
            this.DataItem('体重', `${record.weight}kg`, record.weight, 'weight')
          }
          if (record.height) {
            this.DataItem('身高', `${record.height}cm`, record.height, 'height')
          }
          if (record.headCircumference) {
            this.DataItem('头围', `${record.headCircumference}cm`, record.headCircumference, 'head')
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }

      if (record.note) {
        Text(record.note)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(Constants.PADDING_M)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_M)
    .margin({ bottom: 12 })
  }

  getEvaluation(numValue: number, type: 'weight' | 'height' | 'head'): string {
    if (!this.baby) return '正常';
    
    const monthAge = Utils.getMonthAge(this.baby.birthDate);
    let range: GrowthRange;
    
    if (type === 'weight') {
      range = GrowthStandard.getWeightRange(monthAge, this.baby.gender);
    } else if (type === 'height') {
      range = GrowthStandard.getHeightRange(monthAge, this.baby.gender);
    } else {
      range = GrowthStandard.getHeadCircumferenceRange(monthAge, this.baby.gender);
    }
    
    const evaluation = GrowthStandard.evaluateValue(numValue, range);
    return GrowthStandard.getEvaluationText(evaluation);
  }

  getEvaluationColor(numValue: number, type: 'weight' | 'height' | 'head'): ResourceStr {
    if (!this.baby) return $r('app.color.brand_mint');
    
    const monthAge = Utils.getMonthAge(this.baby.birthDate);
    let range: GrowthRange;
    
    if (type === 'weight') {
      range = GrowthStandard.getWeightRange(monthAge, this.baby.gender);
    } else if (type === 'height') {
      range = GrowthStandard.getHeightRange(monthAge, this.baby.gender);
    } else {
      range = GrowthStandard.getHeadCircumferenceRange(monthAge, this.baby.gender);
    }
    
    const evaluation = GrowthStandard.evaluateValue(numValue, range);
    return GrowthStandard.getEvaluationColor(evaluation);
  }

  @Builder DataItem(label: string, value: string, numValue: number, type: 'weight' | 'height' | 'head') {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.6)
        .margin({ bottom: 4 })

      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .margin({ bottom: 4 })

      // WHO 标准对比
      Text(this.getEvaluation(numValue, type))
        .fontSize(10)
        .fontColor(this.getEvaluationColor(numValue, type))
        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        .backgroundColor(this.getEvaluationColor(numValue, type))
        .opacity(0.1)
        .borderRadius(4)
    }
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('< 返回')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
        
        Text('生长记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(this.viewMode === 'add' ? '查看记录' : '添加记录')
          .fontSize(14)
          .fontColor($r('app.color.brand_mint'))
          .onClick(() => {
            this.viewMode = this.viewMode === 'add' ? 'history' : 'add';
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      .backgroundColor($r('app.color.card_layer'))
      .shadow({ radius: 2, color: '#10000000', offsetY: 1 })

      // Content
      if (this.viewMode === 'add') {
        Scroll() {
          Column() {
          // Growth Icon
          Column() {
            Text('📏')
              .fontSize(80)
              .margin({ top: 40, bottom: 30 })
          }

          // Weight
          Column() {
            Text('体重（kg）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({ placeholder: '例如：5.2', text: this.weight })
              .type(InputType.Number)
              .onChange((value: string) => {
                this.weight = value;
              })
              .width('100%')
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 20 })
          }
          .width('85%')

          // Height
          Column() {
            Text('身高（cm）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({ placeholder: '例如：62.5', text: this.heightValue })
              .type(InputType.Number)
              .onChange((value: string) => {
                this.heightValue = value;
              })
              .width('100%')
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 20 })
          }
          .width('85%')

          // Head Circumference
          Column() {
            Text('头围（cm）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({ placeholder: '例如：42.0', text: this.headCircumference })
              .type(InputType.Number)
              .onChange((value: string) => {
                this.headCircumference = value;
              })
              .width('100%')
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 20 })
          }
          .width('85%')

          // Note
          Column() {
            Text('备注（可选）')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextArea({ placeholder: '记录测量环境、方法等', text: this.note })
              .onChange((value: string) => {
                this.note = value;
              })
              .width('100%')
              .height(80)
              .borderRadius(Constants.BORDER_RADIUS_S)
              .margin({ bottom: 30 })
          }
          .width('85%')

          // Tips
          Column() {
            Text('💡 测量建议')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            Text('• 体重：宝宝排空大小便后测量')
              .fontSize(12)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)

            Text('• 身高：宝宝平躺，双腿伸直测量')
              .fontSize(12)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)

            Text('• 头围：软尺从眉弓上方绕过枕骨结节')
              .fontSize(12)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
              .alignSelf(ItemAlign.Start)
          }
          .width('85%')
          .padding(Constants.PADDING_M)
          .backgroundColor('#E3F2FD')
          .borderRadius(Constants.BORDER_RADIUS_S)
          .margin({ bottom: 30 })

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
      } else {
        // History View
        Scroll() {
          Column() {
            // Summary
            if (this.baby) {
              Column() {
                Text('👶')
                  .fontSize(48)
                  .margin({ top: 20, bottom: 12 })

                Text(`${this.baby.name} · ${Utils.getMonthAge(this.baby.birthDate)}个月`)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                  .margin({ bottom: 8 })

                Text(`共 ${this.historyRecords.length} 条生长记录`)
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                  .opacity(0.6)
                  .margin({ bottom: 20 })
              }
              .width('100%')
            }

            // Records List
            if (this.historyRecords.length > 0) {
              Column() {
                Text('记录列表')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 12 })

                ForEach(this.historyRecords, (record: GrowthRecord) => {
                  this.HistoryRecordCard(record)
                })
              }
              .width('85%')
            } else {
              Column() {
                Text('📊')
                  .fontSize(80)
                  .margin({ top: 60, bottom: 16 })

                Text('还没有生长记录')
                  .fontSize(16)
                  .fontColor($r('app.color.text_primary'))
                  .opacity(0.6)

                Button('添加第一条记录')
                  .onClick(() => {
                    this.viewMode = 'add';
                  })
                  .margin({ top: 20 })
                  .backgroundColor($r('app.color.brand_mint'))
                  .fontColor($r('app.color.text_primary'))
                  .height(44)
              }
              .width('100%')
              .height('60%')
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('100%')
          .padding({ bottom: 40 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }
}
