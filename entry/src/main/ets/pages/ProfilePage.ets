import { Constants } from '../common/Constants';
import { DataExportManager } from '../common/DataExportManager';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';

@Component
export struct ProfilePage {
  @StorageLink('currentBabyId') currentBabyId: string = 'baby_001';
  @State userName: string = '妈妈';
  @State userAvatar: string = 'M';

  build() {
    Column() {
      Scroll() {
        Column() {
          // 用户信息卡片
          Column() {
            // 用户头像
            Stack() {
              Circle({ width: 80, height: 80 })
                .fill($r('app.color.brand_mint'))
                .opacity(0.2)
              
              Text(this.userAvatar)
                .fontSize(36)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.brand_mint'))
            }
            .margin({ bottom: 16 })

            // 用户名称
            Text(this.userName)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text('照护者')
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
          }
          .width('100%')
          .padding(32)
          .backgroundColor($r('app.color.card_layer'))
          .borderRadius(24)
          .margin({ bottom: 20 })
          .shadow({ radius: 6, color: '#10000000', offsetY: 3 })

          // 宝宝管理
          Column() {
            Text('宝宝管理')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            this.MenuButton('宝宝列表', '管理所有宝宝信息', () => {
              router.pushUrl({ url: 'pages/BabyManagementPage' });
            })
          }
          .width('100%')
          .margin({ bottom: 20 })

          // 数据管理
          Column() {
            Text('数据管理')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            this.MenuButton('导出数据', '导出所有记录数据', () => {
              this.exportData();
            })
            this.MenuButton('云端同步', '同步数据到云端', () => {
              promptAction.showToast({ message: '云端同步功能开发中...', duration: 2000 });
            })
          }
          .width('100%')
          .margin({ bottom: 20 })

          // 设置
          Column() {
            Text('设置')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            this.MenuButton('提醒设置', '设置喂奶、换尿布等提醒', () => {
              promptAction.showToast({ message: '提醒设置功能开发中...', duration: 2000 });
            })
            this.MenuButton('主题设置', '更改应用主题', () => {
              promptAction.showToast({ message: '主题设置功能开发中...', duration: 2000 });
            })
            this.MenuButton('隐私设置', '管理数据隐私', () => {
              promptAction.showToast({ message: '隐私设置功能开发中...', duration: 2000 });
            })
          }
          .width('100%')
          .margin({ bottom: 20 })

          // 关于
          Column() {
            Text('关于')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            this.MenuButton('帮助与反馈', '获取帮助或提交反馈', () => {
              promptAction.showToast({ message: '帮助与反馈功能开发中...', duration: 2000 });
            })
            this.MenuButton('关于我们', '了解萌宝食光', () => {
              promptAction.showToast({ message: '版本 1.0.0', duration: 2000 });
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding({ top: 20, bottom: 100, left: 20, right: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }

  @Builder MenuButton(title: string, subtitle: string, onClick: () => void) {
    Column() {
      Row() {
        Column() {
          Text(title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 4 })
          
          Text(subtitle)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.5)
            .alignSelf(ItemAlign.Start)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('>')
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.3)
      }
      .width('100%')
      .padding(20)
    }
    .width('100%')
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(16)
    .margin({ bottom: 12 })
    .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
    .onClick(onClick)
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
      const fileName = `babytime_${new Date().getTime()}.json`;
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
}
