import { Constants } from '../common/Constants';
import promptAction from '@ohos.promptAction';

interface FamilyMember {
  id: string;
  name: string;
  role: 'father' | 'mother' | 'grandparent' | 'nanny' | 'other';
  avatarColor: string;
  isAdmin: boolean;
  isOnline: boolean;
  lastActivity?: string;
}

@Component
export struct FamilyPage {
  @State members: FamilyMember[] = [
    {
      id: 'm1',
      name: '妈妈',
      role: 'mother',
      avatarColor: '#FF8B94',
      isAdmin: true,
      isOnline: true,
      lastActivity: '刚刚记录了哺乳'
    },
    {
      id: 'm2',
      name: '爸爸',
      role: 'father',
      avatarColor: '#A8E6CF',
      isAdmin: true,
      isOnline: false,
      lastActivity: '2小时前记录了换尿布'
    },
    {
      id: 'm3',
      name: '奶奶',
      role: 'grandparent',
      avatarColor: '#FFD3B6',
      isAdmin: false,
      isOnline: true,
      lastActivity: '30分钟前查看了数据'
    }
  ];

  @State showAddDialog: boolean = false;
  @State newMemberName: string = '';
  @State newMemberRole: 'father' | 'mother' | 'grandparent' | 'nanny' | 'other' = 'other';

  getRoleText(role: string): string {
    switch (role) {
      case 'father': return '爸爸';
      case 'mother': return '妈妈';
      case 'grandparent': return '长辈';
      case 'nanny': return '月嫂';
      default: return '其他';
    }
  }

  @Builder MemberCard(member: FamilyMember) {
    Row() {
      // Avatar
      Stack() {
        Circle({ width: 50, height: 50 })
          .fill(member.avatarColor)
          .opacity(0.3)

        Text(member.name.substring(0, 1))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(member.avatarColor)

        // Online Indicator
        if (member.isOnline) {
          Circle({ width: 12, height: 12 })
            .fill('#4CAF50')
            .border({ width: 2, color: $r('app.color.card_layer') })
            .position({ x: 38, y: 0 })
        }
      }
      .margin({ right: 16 })

      // Info
      Column() {
        Row() {
          Text(member.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          Text(this.getRoleText(member.role))
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.6)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor($r('app.color.bg_layer'))
            .borderRadius(4)
            .margin({ left: 8 })

          if (member.isAdmin) {
            Text('管理员')
              .fontSize(12)
              .fontColor($r('app.color.brand_mint'))
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor('#E8F5E9')
              .borderRadius(4)
              .margin({ left: 4 })
          }
        }

        if (member.lastActivity) {
          Text(member.lastActivity)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .opacity(0.5)
            .margin({ top: 4 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // Actions
      Text('>')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .opacity(0.3)
    }
    .width('100%')
    .padding(Constants.PADDING_M)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_M)
    .margin({ bottom: 12 })
    .onClick(() => {
      promptAction.showToast({ message: `查看 ${member.name} 的详情`, duration: 1500 });
    })
  }

  build() {
    Column() {
      // Header
      Row() {
        Text('家庭成员')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        Button('+ 添加成员')
          .onClick(() => {
            promptAction.showToast({ message: '添加成员功能开发中...', duration: 2000 });
          })
          .backgroundColor($r('app.color.brand_mint'))
          .fontColor($r('app.color.text_primary'))
          .fontSize(14)
          .height(36)
      }
      .width('100%')
      .height(56)
      .padding({ left: Constants.PADDING_M, right: Constants.PADDING_M })

      Scroll() {
        Column() {
          // Online Status
          Row() {
            Circle({ width: 8, height: 8 })
              .fill('#4CAF50')
              .margin({ right: 8 })

            Text(`${this.members.filter(m => m.isOnline).length} 位成员在线`)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .opacity(0.6)
          }
          .margin({ bottom: 16 })

          // Members List
          Column() {
            ForEach(this.members, (member: FamilyMember) => {
              this.MemberCard(member)
            })
          }
          .width('100%')
          .margin({ bottom: 30 })

          // Features
          Column() {
            Text('协同功能')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 16 })

            this.FeatureCard('🔄', '实时同步', '家庭成员的记录自动同步')
            this.FeatureCard('👀', '操作可见', '可以看到谁正在记录')
            this.FeatureCard('📱', 'NFC交接', '碰一碰快速交接照看任务', true)
            this.FeatureCard('🔔', '动态提醒', '重要事项通知所有成员')
          }
          .width('100%')
        }
        .width('100%')
        .padding(Constants.PADDING_M)
        .padding({ bottom: 40 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.bg_layer'))
  }

  @Builder FeatureCard(icon: string, title: string, desc: string, comingSoon: boolean = false) {
    Row() {
      Text(icon)
        .fontSize(32)
        .margin({ right: 16 })

      Column() {
        Row() {
          Text(title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))

          if (comingSoon) {
            Text('开发中')
              .fontSize(12)
              .fontColor($r('app.color.status_caution'))
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor('#FFF8E1')
              .borderRadius(4)
              .margin({ left: 8 })
          }
        }

        Text(desc)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .opacity(0.6)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(Constants.PADDING_M)
    .backgroundColor($r('app.color.card_layer'))
    .borderRadius(Constants.BORDER_RADIUS_S)
    .margin({ bottom: 12 })
  }
}
