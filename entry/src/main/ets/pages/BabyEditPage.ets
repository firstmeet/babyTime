import { Baby } from '../model/Types';
import { BabyRepository } from '../model/BabyRepository';
import { Constants } from '../common/Constants';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import util from '@ohos.util';

/**
 * 主题颜色选项接口
 */
interface ThemeColorOption {
  color: string;
  name: string;
}

@Entry
@Component
export struct BabyEditPage {
  @State isEditMode: boolean = false;
  @State babyId: string = '';
  @State babyName: string = '';
  @State babyGender: 'male' | 'female' = 'male';
  @State babyBirthDate: number = Date.now();
  @State babyThemeColor: string = '#FFD3B6';
  @State isLoading: boolean = false;
  @State showDatePicker: boolean = false;

  async aboutToAppear() {
    // 从路由参数获取宝宝ID（如果是编辑模式）
    const params = router.getParams() as Record<string, string>;
    if (params && params['babyId']) {
      this.isEditMode = true;
      this.babyId = params['babyId'];
      await this.loadBabyInfo();
    }
  }

  async loadBabyInfo() {
    try {
      this.isLoading = true;
      const babyRepo = BabyRepository.getInstance();
      const baby = await babyRepo.getBabyById(this.babyId);
      
      if (baby) {
        this.babyName = baby.name;
        this.babyGender = baby.gender;
        this.babyBirthDate = baby.birthDate;
        this.babyThemeColor = baby.themeColor;
      }
    } catch (error) {
      console.error('[BabyEditPage] Failed to load baby info:', JSON.stringify(error));
      promptAction.showToast({ message: '加载失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  async saveBaby() {
    try {
      // 验证输入
      if (this.babyName.trim() === '') {
        promptAction.showToast({ message: '请输入宝宝姓名', duration: 2000 });
        return;
      }

      this.isLoading = true;
      const babyRepo = BabyRepository.getInstance();

      if (this.isEditMode) {
        // 更新现有宝宝
        const baby = await babyRepo.getBabyById(this.babyId);
        if (baby) {
          baby.name = this.babyName.trim();
          baby.gender = this.babyGender;
          baby.birthDate = this.babyBirthDate;
          baby.themeColor = this.babyThemeColor;
          await babyRepo.updateBaby(baby);
          promptAction.showToast({ message: '保存成功', duration: 2000 });
        }
      } else {
        // 添加新宝宝
        const newBaby = new Baby(
          util.generateRandomUUID(),
          this.babyName.trim(),
          this.babyGender,
          this.babyBirthDate,
          this.babyThemeColor
        );
        await babyRepo.insertBaby(newBaby);
        promptAction.showToast({ message: '添加成功', duration: 2000 });
      }

      router.back();
    } catch (error) {
      console.error('[BabyEditPage] Failed to save baby:', JSON.stringify(error));
      promptAction.showToast({ message: '保存失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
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

        Text(this.isEditMode ? '编辑宝宝' : '添加宝宝')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Row().width(40).height(40)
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
        // 编辑表单
        Scroll() {
          Column() {
            // 姓名输入
            Column() {
              Text('宝宝姓名')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              TextInput({ text: this.babyName, placeholder: '请输入宝宝姓名' })
                .onChange((value: string) => {
                  this.babyName = value;
                })
                .width('100%')
                .height(48)
                .borderRadius(16)
                .backgroundColor($r('app.color.card_layer'))
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(24)
            .margin({ bottom: 16 })
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })

            // 性别选择
            Column() {
              Text('性别')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              Row() {
                Button('男宝')
                  .onClick(() => this.babyGender = 'male')
                  .backgroundColor(this.babyGender === 'male' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)
                  .height(48)
                  .borderRadius(16)

                Button('女宝')
                  .onClick(() => this.babyGender = 'female')
                  .backgroundColor(this.babyGender === 'female' ? $r('app.color.brand_peach') : $r('app.color.bg_layer'))
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)
                  .height(48)
                  .borderRadius(16)
                  .margin({ left: 12 })
              }
              .width('100%')
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(24)
            .margin({ bottom: 16 })
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })

            // 出生日期
            Column() {
              Text('出生日期')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 })

              if (!this.showDatePicker) {
                Row() {
                  Text(this.formatDate(this.babyBirthDate))
                    .fontSize(16)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)

                  Text('修改')
                    .fontSize(14)
                    .fontColor($r('app.color.brand_mint'))
                }
                .width('100%')
                .height(48)
                .padding({ left: 16, right: 16 })
                .backgroundColor($r('app.color.bg_layer'))
                .borderRadius(16)
                .onClick(() => {
                  this.showDatePicker = true;
                })
              } else {
                Column() {
                  DatePicker({
                    start: new Date('1990-1-1'),
                    end: new Date(),
                    selected: new Date(this.babyBirthDate)
                  })
                  .onChange((value: DatePickerResult) => {
                    if (value.year !== undefined && value.month !== undefined && value.day !== undefined) {
                      const selectedDate = new Date(value.year, value.month, value.day);
                      this.babyBirthDate = selectedDate.getTime();
                    }
                  })
                  
                  Button('确定')
                    .onClick(() => {
                      this.showDatePicker = false;
                    })
                    .backgroundColor($r('app.color.brand_mint'))
                    .fontColor($r('app.color.text_primary'))
                    .width('100%')
                    .height(40)
                    .borderRadius(20)
                    .margin({ top: 12 })
                }
                .width('100%')
                .padding(16)
                .backgroundColor($r('app.color.bg_layer'))
                .borderRadius(16)
              }
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(24)
            .margin({ bottom: 16 })
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })

            // 主题色选择
            Column() {
              Text('主题色')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .opacity(0.7)
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 16 })

              Row() {
                ForEach([
                  { color: '#FFD3B6', name: '桃色' } as ThemeColorOption,
                  { color: '#A8E6CF', name: '绿色' } as ThemeColorOption,
                  { color: '#FF8B94', name: '粉色' } as ThemeColorOption,
                  { color: '#DCEDC1', name: '青色' } as ThemeColorOption
                ], (item: ThemeColorOption) => {
                  Column() {
                    Circle({ width: 56, height: 56 })
                      .fill(item.color)
                      .border({
                        width: this.babyThemeColor === item.color ? 4 : 0,
                        color: $r('app.color.text_primary')
                      })
                      .shadow({ 
                        radius: this.babyThemeColor === item.color ? 8 : 4, 
                        color: this.babyThemeColor === item.color ? '#40000000' : '#10000000',
                        offsetY: 2 
                      })
                      .onClick(() => this.babyThemeColor = item.color)
                    
                    Text(item.name)
                      .fontSize(12)
                      .fontColor($r('app.color.text_primary'))
                      .margin({ top: 8 })
                  }
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceAround)
            }
            .width('100%')
            .padding(20)
            .backgroundColor($r('app.color.card_layer'))
            .borderRadius(24)
            .margin({ bottom: 24 })
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })

            // 保存按钮
            Button(this.isEditMode ? '保存修改' : '添加宝宝')
              .onClick(() => {
                this.saveBaby();
              })
              .backgroundColor($r('app.color.brand_mint'))
              .fontColor($r('app.color.text_primary'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .width('100%')
              .height(52)
              .borderRadius(26)
              .shadow({ radius: 6, color: '#40A8E6CF', offsetY: 3 })
          }
          .width('100%')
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
}
