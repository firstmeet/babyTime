import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { DatabaseManager } from '../common/DatabaseManager';
import { VaccineManager } from '../common/VaccineManager';
import { BabyRepository } from '../model/BabyRepository';
import { Baby } from '../model/Types';
import util from '@ohos.util';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');

    // 初始化数据库
    try {
      const dbManager = DatabaseManager.getInstance();
      await dbManager.initDatabase(this.context);
      hilog.info(DOMAIN, 'testTag', 'Database initialized');

      // 初始化疫苗管理器
      const vaccineManager = VaccineManager.getInstance();
      await vaccineManager.init(this.context);
      hilog.info(DOMAIN, 'testTag', 'VaccineManager initialized');

      // 初始化默认宝宝数据（如果数据库为空）
      await this.initDefaultData();
    } catch (error) {
      hilog.error(DOMAIN, 'testTag', 'Failed to initialize: %{public}s', JSON.stringify(error));
    }
  }

  /**
   * 初始化默认数据
   */
  private async initDefaultData(): Promise<void> {
    try {
      const babyRepo = BabyRepository.getInstance();
      const babies = await babyRepo.getAllBabies();

      if (babies.length === 0) {
        // 创建默认宝宝
        const defaultBaby = new Baby(
          util.generateRandomUUID(true),
          'Tim',
          'male',
          new Date().getTime() - 1000 * 60 * 60 * 24 * 60, // 60 days old
          '#FFD3B6'
        );
        await babyRepo.insertBaby(defaultBaby);
        
        // 将当前宝宝 ID 存储到 AppStorage
        AppStorage.setOrCreate('currentBabyId', defaultBaby.id);
        hilog.info(DOMAIN, 'testTag', 'Default baby created');
      } else {
        // 使用第一个宝宝作为当前宝宝
        AppStorage.setOrCreate('currentBabyId', babies[0].id);
      }
    } catch (error) {
      hilog.error(DOMAIN, 'testTag', 'Failed to init default data: %{public}s', JSON.stringify(error));
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}