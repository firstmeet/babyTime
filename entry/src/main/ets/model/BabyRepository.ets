import relationalStore from '@ohos.data.relationalStore';
import { DatabaseManager } from '../common/DatabaseManager';
import { Baby } from '../model/Types';
import util from '@ohos.util';

export class BabyRepository {
  private static instance: BabyRepository;
  private dbManager: DatabaseManager;

  private constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  public static getInstance(): BabyRepository {
    if (!BabyRepository.instance) {
      BabyRepository.instance = new BabyRepository();
    }
    return BabyRepository.instance;
  }

  /**
   * 插入宝宝档案
   */
  public async insertBaby(baby: Baby): Promise<number> {
    try {
      const store = this.dbManager.getStore();
      const valueBucket: relationalStore.ValuesBucket = {
        baby_id: baby.id,
        name: baby.name,
        gender: baby.gender,
        birth_date: baby.birthDate,
        theme_color: baby.themeColor,
        avatar_url: baby.avatarUrl ?? null,
        is_sync: 0
      };

      const rowId = await store.insert('Baby', valueBucket);
      console.info('[BabyRepository] Baby inserted with rowId:', rowId);
      return rowId;
    } catch (error) {
      console.error('[BabyRepository] Failed to insert baby:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 查询所有宝宝
   */
  public async getAllBabies(): Promise<Baby[]> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Baby');
      const resultSet = await store.query(predicates);
      const babies: Baby[] = [];

      while (resultSet.goToNextRow()) {
        const baby = this.parseResultSetToBaby(resultSet);
        if (baby) {
          babies.push(baby);
        }
      }

      resultSet.close();
      console.info(`[BabyRepository] Found ${babies.length} babies`);
      return babies;
    } catch (error) {
      console.error('[BabyRepository] Failed to query babies:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 根据 ID 查询宝宝
   */
  public async getBabyById(babyId: string): Promise<Baby | null> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Baby');
      predicates.equalTo('baby_id', babyId);

      const resultSet = await store.query(predicates);
      let baby: Baby | null = null;

      if (resultSet.goToFirstRow()) {
        baby = this.parseResultSetToBaby(resultSet);
      }

      resultSet.close();
      return baby;
    } catch (error) {
      console.error('[BabyRepository] Failed to query baby:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 更新宝宝档案
   */
  public async updateBaby(baby: Baby): Promise<void> {
    try {
      const store = this.dbManager.getStore();
      const valueBucket: relationalStore.ValuesBucket = {
        name: baby.name,
        gender: baby.gender,
        birth_date: baby.birthDate,
        theme_color: baby.themeColor,
        avatar_url: baby.avatarUrl ?? null,
        is_sync: 0 // Reset sync status on update
      };

      const predicates = new relationalStore.RdbPredicates('Baby');
      predicates.equalTo('baby_id', baby.id);

      await store.update(valueBucket, predicates);
      console.info(`[BabyRepository] Updated baby ${baby.id}`);
    } catch (error) {
      console.error('[BabyRepository] Failed to update baby:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 删除宝宝档案
   */
  public async deleteBaby(babyId: string): Promise<void> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Baby');
      predicates.equalTo('baby_id', babyId);

      await store.delete(predicates);
      console.info(`[BabyRepository] Deleted baby ${babyId}`);
    } catch (error) {
      console.error('[BabyRepository] Failed to delete baby:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 解析结果集到 Baby 对象
   */
  private parseResultSetToBaby(resultSet: relationalStore.ResultSet): Baby | null {
    try {
      const babyId = resultSet.getString(resultSet.getColumnIndex('baby_id'));
      const name = resultSet.getString(resultSet.getColumnIndex('name'));
      const gender = resultSet.getString(resultSet.getColumnIndex('gender')) as 'male' | 'female';
      const birthDate = resultSet.getLong(resultSet.getColumnIndex('birth_date'));
      const themeColor = resultSet.getString(resultSet.getColumnIndex('theme_color'));

      const baby = new Baby(babyId, name, gender, birthDate, themeColor);

      const avatarUrlIndex = resultSet.getColumnIndex('avatar_url');
      if (!resultSet.isColumnNull(avatarUrlIndex)) {
        baby.avatarUrl = resultSet.getString(avatarUrlIndex);
      }

      return baby;
    } catch (error) {
      console.error('[BabyRepository] Failed to parse baby:', JSON.stringify(error));
      return null;
    }
  }
}
