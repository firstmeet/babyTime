import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { notificationManager } from '@kit.NotificationKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { wantAgent, WantAgent } from '@kit.AbilityKit';

export interface MedicineReminder {
  id: string;
  medicineName: string;
  dosage: string;
  intervalHours: number;
  nextReminderTime: number;
  reminderId?: number; // 系统提醒 ID
}

export class ReminderManager {
  private static instance: ReminderManager;

  private constructor() {}

  public static getInstance(): ReminderManager {
    if (!ReminderManager.instance) {
      ReminderManager.instance = new ReminderManager();
    }
    return ReminderManager.instance;
  }

  /**
   * 创建喂药提醒
   */
  public async createMedicineReminder(reminder: MedicineReminder): Promise<number> {
    try {
      // 构建 WantAgent（点击通知后的跳转行为）
      const wantAgentInfo: wantAgent.WantAgentInfo = {
        wants: [
          {
            bundleName: 'com.song.babytime',
            abilityName: 'EntryAbility',
            parameters: {
              reminderType: 'medicine',
              medicineName: reminder.medicineName
            }
          }
        ],
        actionType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0
      };
      const clickWantAgent: WantAgent = await wantAgent.getWantAgent(wantAgentInfo);

      // 创建提醒请求
      const targetReminderAgent: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: new Date(reminder.nextReminderTime).getHours(),
        minute: new Date(reminder.nextReminderTime).getMinutes(),
        daysOfWeek: [], // 空数组表示不重复
        title: '喂药提醒',
        content: `${reminder.medicineName} - ${reminder.dosage}`,
        expiredContent: '您有一条喂药提醒过期',
        ringDuration: 5, // 铃声持续时间（秒）
        snoozeTimes: 3, // 最多延迟3次
        timeInterval: reminder.intervalHours * 60 * 60, // 间隔时间（秒）
        actionButton: [
          {
            title: '已喂药',
            type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_CLOSE
          },
          {
            title: '稍后提醒',
            type: reminderAgentManager.ActionButtonType.ACTION_BUTTON_TYPE_SNOOZE
          }
        ],
        wantAgent: {
          pkgName: 'com.song.babytime',
          abilityName: 'EntryAbility'
        },
        maxScreenWantAgent: {
          pkgName: 'com.song.babytime',
          abilityName: 'EntryAbility'
        },
        notificationId: 100,
        slotType: notificationManager.SlotType.SOCIAL_COMMUNICATION
      };

      const reminderId = await reminderAgentManager.publishReminder(targetReminderAgent);
      console.info('[ReminderManager] Medicine reminder created with ID:', reminderId);
      return reminderId;
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to create reminder:', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }

  /**
   * 取消提醒
   */
  public async cancelReminder(reminderId: number): Promise<void> {
    try {
      await reminderAgentManager.cancelReminder(reminderId);
      console.info('[ReminderManager] Reminder cancelled:', reminderId);
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to cancel reminder:', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }

  /**
   * 获取所有有效提醒
   */
  public async getAllReminders(): Promise<Array<reminderAgentManager.ReminderRequest>> {
    try {
      const reminders = await reminderAgentManager.getValidReminders();
      console.info('[ReminderManager] Valid reminders count:', reminders.length);
      return reminders;
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to get reminders:', JSON.stringify(err));
      return [];
    }
  }

  /**
   * 取消所有提醒
   */
  public async cancelAllReminders(): Promise<void> {
    try {
      await reminderAgentManager.cancelAllReminders();
      console.info('[ReminderManager] All reminders cancelled');
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to cancel all reminders:', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }

  /**
   * 请求通知权限
   */
  public async requestNotificationPermission(): Promise<boolean> {
    try {
      await notificationManager.requestEnableNotification();
      console.info('[ReminderManager] Notification permission granted');
      return true;
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to request notification permission:', JSON.stringify(err));
      return false;
    }
  }

  /**
   * 检查通知权限
   */
  public async isNotificationEnabled(): Promise<boolean> {
    try {
      const isEnabled = await notificationManager.isNotificationEnabled();
      console.info('[ReminderManager] Notification enabled:', isEnabled);
      return isEnabled;
    } catch (error) {
      const err = error as BusinessError;
      console.error('[ReminderManager] Failed to check notification status:', JSON.stringify(err));
      return false;
    }
  }
}
