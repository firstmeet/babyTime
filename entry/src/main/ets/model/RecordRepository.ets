import relationalStore from '@ohos.data.relationalStore';
import { DatabaseManager } from '../common/DatabaseManager';
import { Record, RecordType, BreastfeedingRecord, BottleRecord, DiaperRecord } from '../model/Types';
import util from '@ohos.util';

export class RecordRepository {
  private static instance: RecordRepository;
  private dbManager: DatabaseManager;

  private constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  public static getInstance(): RecordRepository {
    if (!RecordRepository.instance) {
      RecordRepository.instance = new RecordRepository();
    }
    return RecordRepository.instance;
  }

  /**
   * 生成 UUID
   */
  private generateUUID(): string {
    return util.generateRandomUUID(true);
  }

  /**
   * 插入记录
   */
  public async insertRecord(record: Record): Promise<number> {
    try {
      const store = this.dbManager.getStore();
      const valueBucket: relationalStore.ValuesBucket = {
        log_id: record.id,
        baby_id: record.babyId,
        type: record.type,
        start_time: record.startTime,
        end_time: record.endTime ?? null,
        created_by: record.createdBy,
        note: record.note ?? null,
        is_sync: record.isSync
      };

      // 根据类型添加特定字段
      if (record instanceof BreastfeedingRecord) {
        valueBucket.side_index = record.sideIndex;
        valueBucket.amount = record.duration;
      } else if (record instanceof BottleRecord) {
        valueBucket.amount = record.amount;
        valueBucket.formula_brand = record.formulaBrand ?? null;
      } else if (record instanceof DiaperRecord) {
        valueBucket.diaper_type = record.diaperType;
        valueBucket.diaper_color = record.color ?? null;
        valueBucket.diaper_texture = record.texture ?? null;
      }

      const rowId = await store.insert('Activity_Log', valueBucket);
      console.info('[RecordRepository] Record inserted with rowId:', rowId);
      return rowId;
    } catch (error) {
      console.error('[RecordRepository] Failed to insert record:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 查询宝宝的所有记录
   */
  public async getRecordsByBabyId(babyId: string): Promise<Record[]> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Activity_Log');
      predicates.equalTo('baby_id', babyId).orderByDesc('start_time');

      const resultSet = await store.query(predicates);
      const records: Record[] = [];

      while (resultSet.goToNextRow()) {
        const record = this.parseResultSetToRecord(resultSet);
        if (record) {
          records.push(record);
        }
      }

      resultSet.close();
      console.info(`[RecordRepository] Found ${records.length} records for baby ${babyId}`);
      return records;
    } catch (error) {
      console.error('[RecordRepository] Failed to query records:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 查询未同步的记录
   */
  public async getUnsyncedRecords(): Promise<Record[]> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Activity_Log');
      predicates.equalTo('is_sync', 0);

      const resultSet = await store.query(predicates);
      const records: Record[] = [];

      while (resultSet.goToNextRow()) {
        const record = this.parseResultSetToRecord(resultSet);
        if (record) {
          records.push(record);
        }
      }

      resultSet.close();
      return records;
    } catch (error) {
      console.error('[RecordRepository] Failed to query unsynced records:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 更新同步状态
   */
  public async updateSyncStatus(logId: string, isSynced: boolean): Promise<void> {
    try {
      const store = this.dbManager.getStore();
      const valueBucket: relationalStore.ValuesBucket = {
        is_sync: isSynced ? 1 : 0
      };
      const predicates = new relationalStore.RdbPredicates('Activity_Log');
      predicates.equalTo('log_id', logId);

      await store.update(valueBucket, predicates);
      console.info(`[RecordRepository] Updated sync status for ${logId}`);
    } catch (error) {
      console.error('[RecordRepository] Failed to update sync status:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 删除记录
   */
  public async deleteRecord(logId: string): Promise<void> {
    try {
      const store = this.dbManager.getStore();
      const predicates = new relationalStore.RdbPredicates('Activity_Log');
      predicates.equalTo('log_id', logId);

      await store.delete(predicates);
      console.info(`[RecordRepository] Deleted record ${logId}`);
    } catch (error) {
      console.error('[RecordRepository] Failed to delete record:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 解析结果集到 Record 对象
   */
  private parseResultSetToRecord(resultSet: relationalStore.ResultSet): Record | null {
    try {
      const logId = resultSet.getString(resultSet.getColumnIndex('log_id'));
      const babyId = resultSet.getString(resultSet.getColumnIndex('baby_id'));
      const type = resultSet.getLong(resultSet.getColumnIndex('type'));
      const startTime = resultSet.getLong(resultSet.getColumnIndex('start_time'));
      const createdBy = resultSet.getString(resultSet.getColumnIndex('created_by'));

      let record: Record;

      switch (type) {
        case RecordType.BREASTFEEDING:
          const sideIndex = resultSet.getLong(resultSet.getColumnIndex('side_index'));
          const duration = resultSet.getDouble(resultSet.getColumnIndex('amount'));
          record = new BreastfeedingRecord(
            logId,
            babyId,
            startTime,
            createdBy,
            sideIndex === 0 ? 'left' : 'right',
            duration
          );
          break;

        case RecordType.BOTTLE:
          const amount = resultSet.getDouble(resultSet.getColumnIndex('amount'));
          const bottleRecord = new BottleRecord(logId, babyId, startTime, createdBy, amount);
          const formulaBrandIndex = resultSet.getColumnIndex('formula_brand');
          if (!resultSet.isColumnNull(formulaBrandIndex)) {
            bottleRecord.formulaBrand = resultSet.getString(formulaBrandIndex);
          }
          record = bottleRecord;
          break;

        case RecordType.DIAPER:
          const diaperTypeIndex = resultSet.getColumnIndex('diaper_type');
          const diaperType = resultSet.getString(diaperTypeIndex) as 'pee' | 'poop' | 'mixed';
          const diaperRecord = new DiaperRecord(logId, babyId, startTime, createdBy, diaperType);
          
          const colorIndex = resultSet.getColumnIndex('diaper_color');
          if (!resultSet.isColumnNull(colorIndex)) {
            diaperRecord.color = resultSet.getString(colorIndex);
          }
          
          const textureIndex = resultSet.getColumnIndex('diaper_texture');
          if (!resultSet.isColumnNull(textureIndex)) {
            diaperRecord.texture = resultSet.getString(textureIndex) as 'watery' | 'pasty' | 'hard';
          }
          record = diaperRecord;
          break;

        default:
          record = new Record(logId, babyId, type, startTime, createdBy);
          break;
      }

      // 通用字段
      const endTimeIndex = resultSet.getColumnIndex('end_time');
      if (!resultSet.isColumnNull(endTimeIndex)) {
        record.endTime = resultSet.getLong(endTimeIndex);
      }

      const noteIndex = resultSet.getColumnIndex('note');
      if (!resultSet.isColumnNull(noteIndex)) {
        record.note = resultSet.getString(noteIndex);
      }

      record.isSync = resultSet.getLong(resultSet.getColumnIndex('is_sync'));

      return record;
    } catch (error) {
      console.error('[RecordRepository] Failed to parse record:', JSON.stringify(error));
      return null;
    }
  }

  /**
   * 数据验证：检查奶量是否合理
   */
  public validateBottleAmount(amount: number): boolean {
    if (amount > 500) {
      console.warn('[RecordRepository] Bottle amount exceeds 500ml, might be abnormal');
      return false;
    }
    return true;
  }
}
