import { Baby } from '../model/Types';
import { BabyRepository } from '../model/BabyRepository';
import { Constants } from '../common/Constants';
import { DataExportManager } from '../common/DataExportManager';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';

/**
 * 主题颜色选项接口
 */
interface ThemeColorOption {
  color: string;
  name: string;
}

@Component
export struct ProfilePage {
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  @State baby: Baby | null = null;
  @State isEditing: boolean = false;
  
  @State editName: string = '';
  @State editGender: 'male' | 'female' = 'male';
  @State editBirthDate: number = Date.now();
  @State editThemeColor: string = '#FFD3B6';

  async aboutToAppear() {
    await this.loadBabyInfo();
  }

  async loadBabyInfo() {
    try {
      const babyRepo = BabyRepository.getInstance();
      this.baby = await babyRepo.getBabyById(this.currentBabyId);
      
      if (this.baby) {
        this.editName = this.baby.name;
        this.editGender = this.baby.gender;
        this.editBirthDate = this.baby.birthDate;
        this.editThemeColor = this.baby.themeColor;
      }
    } catch (error) {
      console.error('[ProfilePage] Failed to load baby info:', JSON.stringify(error));
    }
  }

  async saveBabyInfo() {
    try {
      if (!this.baby) return;

      if (this.editName.trim() === '') {
        promptAction.showToast({ message: '请输入宝宝姓名', duration: 2000 });
        return;
      }

      this.baby.name = this.editName.trim();
      this.baby.gender = this.editGender;
      this.baby.birthDate = this.editBirthDate;
      this.baby.themeColor = this.editThemeColor;

      const babyRepo = BabyRepository.getInstance();
      await babyRepo.updateBaby(this.baby);

      this.isEditing = false;
      promptAction.showToast({ message: '保存成功', duration: 2000 });
    } catch (error) {
      console.error('[ProfilePage] Failed to save baby info:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    }
  }

  getMonthAge(): number {
    if (!this.baby) return 0;
    const diffTime = Date.now() - this.baby.birthDate;
    const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24));
    return Math.floor(diffDays / 30);
  }

  getDayAge(): number {
    if (!this.baby) return 0;
    const diffTime = Date.now() - this.baby.birthDate;
    return Math.floor(diffTime / (1000 * 60 * 60 * 24));
  }

  formatBirthDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  getStageText(): string {
    const months = this.getMonthAge();
    if (months < 1) return '新生儿期';
    if (months <= 3) return '月子期';
    if (months <= 12) return '婴儿期';
    if (months <= 36) return '幼儿期';
    return '学龄前';
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('宝宝档案')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        if (!this.isEditing) {
          Button('编辑')
            .onClick(() => this.isEditing = true)
            .backgroundColor($r('app.color.brand_peach'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(14)
            .height(36)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
      .justifyContent(FlexAlign.SpaceBetween)

      Scroll() {
        Column() {
          if (this.baby) {
            // Avatar Section
            Column() {
              Stack() {
                Circle({ width: 100, height: 100 })
                  .fill(this.editThemeColor)
                  .opacity(0.2)
                
                Text(this.isEditing ? this.editName.substring(0, 1) : this.baby.name.substring(0, 1))
                  .fontSize(40)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.editThemeColor)
              }
              .margin({ top: 20, bottom: 16 })

              if (!this.isEditing) {
                Text(this.baby.name)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.text_primary'))

                Text(`${this.getStageText()} · ${this.getMonthAge()}个月${this.getDayAge() % 30}天`)
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                  .opacity(0.6)
                  .margin({ top: 8 })
              }
            }
            .width('100%')
            .margin({ bottom: 30 })

            // Info Cards
            if (this.isEditing) {
              // Edit Mode
              Column() {
                // Name
                Column() {
                  Text('姓名 *')
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 8 })

                  TextInput({ text: this.editName })
                    .onChange((value: string) => {
                      this.editName = value;
                    })
                    .width('100%')
                    .borderRadius(Constants.BORDER_RADIUS_S)
                    .margin({ bottom: 20 })
                }
                .width('100%')

                // Gender
                Column() {
                  Text('性别')
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 12 })

                  Row() {
                    Button('男宝')
                      .onClick(() => this.editGender = 'male')
                      .backgroundColor(this.editGender === 'male' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                      .fontColor($r('app.color.text_primary'))
                      .width(100)
                      .height(40)

                    Button('女宝')
                      .onClick(() => this.editGender = 'female')
                      .backgroundColor(this.editGender === 'female' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                      .fontColor($r('app.color.text_primary'))
                      .width(100)
                      .height(40)
                      .margin({ left: 16 })
                  }
                  .margin({ bottom: 20 })
                }
                .width('100%')

                // Theme Color
                Column() {
                  Text('主题色')
                    .fontSize(14)
                    .fontColor($r('app.color.text_primary'))
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 12 })

                  Row() {
                    ForEach([
                      { color: '#FFD3B6', name: '桃色' } as ThemeColorOption,
                      { color: '#A8E6CF', name: '绿色' } as ThemeColorOption,
                      { color: '#FF8B94', name: '粉色' } as ThemeColorOption,
                      { color: '#DCEDC1', name: '青色' } as ThemeColorOption
                    ], (item: ThemeColorOption) => {
                      Column() {
                        Circle({ width: 50, height: 50 })
                          .fill(item.color)
                          .border({
                            width: this.editThemeColor === item.color ? 3 : 0,
                            color: $r('app.color.text_primary')
                          })
                          .onClick(() => this.editThemeColor = item.color)
                        
                        Text(item.name)
                          .fontSize(12)
                          .fontColor($r('app.color.text_primary'))
                          .margin({ top: 8 })
                      }
                      .margin({ right: 16 })
                    })
                  }
                  .margin({ bottom: 30 })
                }
                .width('100%')

                // Save/Cancel Buttons
                Row() {
                  Button('取消')
                    .onClick(() => {
                      this.isEditing = false;
                      this.loadBabyInfo();
                    })
                    .backgroundColor($r('app.color.bg_layer'))
                    .fontColor($r('app.color.text_primary'))
                    .width(140)
                    .height(50)

                  Button('保存')
                    .onClick(() => {
                      this.saveBabyInfo();
                    })
                    .backgroundColor($r('app.color.brand_mint'))
                    .fontColor($r('app.color.text_primary'))
                    .width(140)
                    .height(50)
                    .margin({ left: 16 })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
              }
              .width('85%')
            } else {
              // View Mode
              Column() {
                // Info Card
                Column() {
                  this.InfoRow('👶', '姓名', this.baby.name)
                  this.InfoRow('⚧', '性别', this.baby.gender === 'male' ? '男宝' : '女宝')
                  this.InfoRow('🎂', '出生日期', this.formatBirthDate(this.baby.birthDate))
                  this.InfoRow('📅', '月龄', `${this.getMonthAge()}个月`)
                  this.InfoRow('🌈', '成长阶段', this.getStageText())
                }
                .width('100%')
                .padding(Constants.PADDING_M)
                .backgroundColor($r('app.color.card_layer'))
                .borderRadius(Constants.BORDER_RADIUS_M)
                .margin({ bottom: 20 })

                // Actions
                Column() {
                  Text('数据管理')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor($r('app.color.text_primary'))
                    .alignSelf(ItemAlign.Start)
                    .margin({ bottom: 16 })

                  this.ActionButton('📤 导出数据', 'export')
                  this.ActionButton('🔄 云端同步', 'sync')
                  this.ActionButton('⚙️ 提醒设置', 'reminder')
                  this.ActionButton('❓ 帮助与反馈', 'help')
                }
                .width('100%')
              }
              .width('85%')
            }
          }
        }
        .width('100%')
        .padding({ top: Constants.PADDING_M, bottom: 40 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }

  @Builder InfoRow(icon: string, label: string, value: string) {
    Row() {
      Text(icon)
        .fontSize(24)
        .margin({ right: 12 })

      Column() {
        Text(label)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .alignSelf(ItemAlign.Start)

        Text(value)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
  }

  async handleAction(action: string) {
    switch (action) {
      case 'export':
        await this.exportData();
        break;
      case 'sync':
        promptAction.showToast({ message: '云端同步功能开发中...', duration: 2000 });
        break;
      case 'reminder':
        promptAction.showToast({ message: '提醒设置功能开发中...', duration: 2000 });
        break;
      case 'help':
        promptAction.showToast({ message: '帮助与反馈功能开发中...', duration: 2000 });
        break;
    }
  }

  async exportData() {
    try {
      promptAction.showToast({ message: '正在导出数据...', duration: 1500 });

      const exportManager = DataExportManager.getInstance();
      const jsonData = await exportManager.exportBabyData(this.currentBabyId);
      const report = await exportManager.generateReport(this.currentBabyId);

      // 获取 context
      const context = getContext(this) as common.UIAbilityContext;

      // 保存 JSON 文件
      const fileName = `babytime_${this.baby?.name}_${new Date().getTime()}.json`;
      const filePath = await exportManager.saveToFile(jsonData, fileName, context);

      promptAction.showDialog({
        title: '导出成功',
        message: `数据已导出到：\n${filePath}`,
        buttons: [
          { text: '查看报告', color: $r('app.color.brand_mint') },
          { text: '确定', color: $r('app.color.text_primary') }
        ]
      }).then((data) => {
        if (data.index === 0) {
          promptAction.showDialog({
            title: '数据报告',
            message: report,
            buttons: [{ text: '确定', color: $r('app.color.brand_mint') }]
          });
        }
      });
    } catch (error) {
      console.error('[ProfilePage] Export failed:', JSON.stringify(error));
      promptAction.showToast({ message: '导出失败', duration: 2000 });
    }
  }

  @Builder ActionButton(text: string, action: string) {
    Row() {
      Text(text)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)

      Text('>')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.3)
    }
    .width('100%')
    .height(50)
    .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_S)
    .margin({ bottom: 12 })
    .onClick(() => {
      this.handleAction(action);
    })
  }
}
