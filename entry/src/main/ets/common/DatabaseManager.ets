import relationalStore from '@ohos.data.relationalStore';
import { Constants } from '../common/Constants';

export class DatabaseManager {
  private static instance: DatabaseManager;
  private store: relationalStore.RdbStore | null = null;

  private constructor() {}

  public static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager();
    }
    return DatabaseManager.instance;
  }

  /**
   * 初始化数据库
   */
  public async initDatabase(context: Context): Promise<void> {
    try {
      this.store = await relationalStore.getRdbStore(context, Constants.STORE_CONFIG);
      await this.createTables();
      console.info('[DatabaseManager] Database initialized successfully');
    } catch (error) {
      console.error('[DatabaseManager] Failed to initialize database:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 创建所有表
   */
  private async createTables(): Promise<void> {
    if (!this.store) {
      throw new Error('Database not initialized');
    }

    // Activity_Log 表
    const createActivityLogTable = `
      CREATE TABLE IF NOT EXISTS Activity_Log (
        log_id TEXT PRIMARY KEY,
        baby_id TEXT NOT NULL,
        type INTEGER NOT NULL,
        start_time INTEGER NOT NULL,
        end_time INTEGER,
        side_index INTEGER,
        amount REAL,
        formula_brand TEXT,
        diaper_type TEXT,
        diaper_color TEXT,
        diaper_texture TEXT,
        note TEXT,
        created_by TEXT,
        is_sync INTEGER DEFAULT 0
      )
    `;

    // Baby 表
    const createBabyTable = `
      CREATE TABLE IF NOT EXISTS Baby (
        baby_id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        gender TEXT NOT NULL,
        birth_date INTEGER NOT NULL,
        theme_color TEXT NOT NULL,
        avatar_url TEXT,
        is_sync INTEGER DEFAULT 0
      )
    `;

    // Timer_State 表（持久化计时器状态）
    const createTimerStateTable = `
      CREATE TABLE IF NOT EXISTS Timer_State (
        id INTEGER PRIMARY KEY,
        baby_id TEXT NOT NULL,
        is_active INTEGER DEFAULT 0,
        side TEXT,
        start_time INTEGER,
        accumulated_left INTEGER DEFAULT 0,
        accumulated_right INTEGER DEFAULT 0
      )
    `;

    try {
      await this.store.executeSql(createActivityLogTable);
      await this.store.executeSql(createBabyTable);
      await this.store.executeSql(createTimerStateTable);
      console.info('[DatabaseManager] Tables created successfully');
    } catch (error) {
      console.error('[DatabaseManager] Failed to create tables:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 获取 RdbStore 实例
   */
  public getStore(): relationalStore.RdbStore {
    if (!this.store) {
      throw new Error('Database not initialized. Call initDatabase first.');
    }
    return this.store;
  }

  /**
   * 关闭数据库
   */
  public async closeDatabase(): Promise<void> {
    if (this.store) {
      await relationalStore.deleteRdbStore(getContext(), Constants.DB_NAME);
      this.store = null;
      console.info('[DatabaseManager] Database closed');
    }
  }
}
