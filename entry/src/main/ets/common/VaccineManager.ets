import { preferences } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 疫苗信息接口
 */
export interface Vaccine {
  id: string;
  name: string;
  monthAge: number; // 建议接种月龄
  description: string;
  doses: number; // 剂次
  isDone: boolean;
  doneDate?: number;
  category: 'required' | 'optional'; // 必须 | 自费
}

/**
 * 疫苗接种状态接口
 */
interface VaccineStatus {
  isDone: boolean;
  doneDate?: number;
}

/**
 * 疫苗管理器 - 使用 Preferences 持久化疫苗接种记录
 */
export class VaccineManager {
  private static instance: VaccineManager;
  private dataPreferences: preferences.Preferences | null = null;
  private readonly PREF_NAME = 'vaccine_data';
  private readonly KEY_PREFIX = 'vaccine_status_';

  private constructor() {}

  public static getInstance(): VaccineManager {
    if (!VaccineManager.instance) {
      VaccineManager.instance = new VaccineManager();
    }
    return VaccineManager.instance;
  }

  /**
   * 初始化 Preferences
   */
  public async init(context: Context): Promise<void> {
    try {
      this.dataPreferences = await preferences.getPreferences(context, this.PREF_NAME);
      console.info('[VaccineManager] Preferences initialized');
    } catch (error) {
      const err = error as BusinessError;
      console.error('[VaccineManager] Failed to init preferences:', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }

  /**
   * 获取所有疫苗列表（包含接种状态）
   */
  public async getAllVaccines(babyId: string): Promise<Vaccine[]> {
    const vaccines = this.getDefaultVaccines();

    if (!this.dataPreferences) {
      return vaccines;
    }

    try {
      // 从 Preferences 中读取每个疫苗的接种状态
      for (let vaccine of vaccines) {
        const key = `${this.KEY_PREFIX}${babyId}_${vaccine.id}`;
        const statusJson = await this.dataPreferences.get(key, '') as string;

        if (statusJson) {
          const status = JSON.parse(statusJson) as VaccineStatus;
          vaccine.isDone = status.isDone;
          vaccine.doneDate = status.doneDate;
        }
      }

      return vaccines;
    } catch (error) {
      console.error('[VaccineManager] Failed to load vaccine status:', JSON.stringify(error));
      return vaccines;
    }
  }

  /**
   * 更新疫苗接种状态
   */
  public async updateVaccineStatus(
    babyId: string,
    vaccineId: string,
    isDone: boolean,
    doneDate?: number
  ): Promise<void> {
    if (!this.dataPreferences) {
      throw new Error('Preferences not initialized');
    }

    try {
      const key = `${this.KEY_PREFIX}${babyId}_${vaccineId}`;
      const status: VaccineStatus = {
        isDone: isDone,
        doneDate: doneDate
      };

      await this.dataPreferences.put(key, JSON.stringify(status));
      await this.dataPreferences.flush();

      console.info('[VaccineManager] Vaccine status updated:', vaccineId);
    } catch (error) {
      console.error('[VaccineManager] Failed to update vaccine status:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 获取默认疫苗列表
   */
  private getDefaultVaccines(): Vaccine[] {
    return [
      {
        id: 'v1',
        name: '卡介苗（BCG）',
        monthAge: 0,
        description: '预防结核病',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v2',
        name: '乙肝疫苗（第1针）',
        monthAge: 0,
        description: '预防乙型肝炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v3',
        name: '乙肝疫苗（第2针）',
        monthAge: 1,
        description: '预防乙型肝炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v4',
        name: '脊灰疫苗（第1针）',
        monthAge: 2,
        description: '预防脊髓灰质炎（小儿麻痹症）',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v5',
        name: '百白破（第1针）',
        monthAge: 3,
        description: '预防百日咳、白喉、破伤风',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v6',
        name: '百白破（第2针）',
        monthAge: 4,
        description: '预防百日咳、白喉、破伤风',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v7',
        name: '百白破（第3针）',
        monthAge: 5,
        description: '预防百日咳、白喉、破伤风',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v8',
        name: '乙肝疫苗（第3针）',
        monthAge: 6,
        description: '预防乙型肝炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v9',
        name: '流脑疫苗（A群）',
        monthAge: 6,
        description: '预防A群流行性脑脊髓膜炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v10',
        name: '麻腮风疫苗（第1针）',
        monthAge: 8,
        description: '预防麻疹、腮腺炎、风疹',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v11',
        name: '乙脑疫苗（第1针）',
        monthAge: 8,
        description: '预防流行性乙型脑炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v12',
        name: '乙脑疫苗（第2针）',
        monthAge: 9,
        description: '预防流行性乙型脑炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v13',
        name: 'A+C流脑疫苗（第1针）',
        monthAge: 12,
        description: '预防A群和C群脑膜炎球菌',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v14',
        name: '甲肝疫苗',
        monthAge: 18,
        description: '预防甲型肝炎',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v15',
        name: '百白破（加强针）',
        monthAge: 18,
        description: '预防百日咳、白喉、破伤风',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v16',
        name: '麻腮风疫苗（第2针）',
        monthAge: 18,
        description: '预防麻疹、腮腺炎、风疹',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      {
        id: 'v17',
        name: 'A+C流脑疫苗（第2针）',
        monthAge: 24,
        description: '预防A群和C群脑膜炎球菌',
        doses: 1,
        isDone: false,
        category: 'required'
      },
      // 自费疫苗
      {
        id: 'v18',
        name: '肺炎疫苗（13价）',
        monthAge: 2,
        description: '预防肺炎球菌感染',
        doses: 4,
        isDone: false,
        category: 'optional'
      },
      {
        id: 'v19',
        name: '轮状病毒疫苗',
        monthAge: 2,
        description: '预防轮状病毒腹泻',
        doses: 1,
        isDone: false,
        category: 'optional'
      },
      {
        id: 'v20',
        name: '流感疫苗',
        monthAge: 6,
        description: '预防流行性感冒',
        doses: 1,
        isDone: false,
        category: 'optional'
      },
      {
        id: 'v21',
        name: '水痘疫苗',
        monthAge: 12,
        description: '预防水痘',
        doses: 1,
        isDone: false,
        category: 'optional'
      },
      {
        id: 'v22',
        name: 'EV71疫苗',
        monthAge: 6,
        description: '预防手足口病',
        doses: 2,
        isDone: false,
        category: 'optional'
      }
    ];
  }

  /**
   * 获取接种进度
   */
  public getProgress(vaccines: Vaccine[]): VaccineProgress {
    const requiredVaccines = vaccines.filter(v => v.category === 'required');
    const doneCount = requiredVaccines.filter(v => v.isDone).length;
    const total = requiredVaccines.length;

    const progress: VaccineProgress = {
      done: doneCount,
      total: total,
      percentage: total > 0 ? Math.round((doneCount / total) * 100) : 0
    };
    return progress;
  }
}

/**
 * 疫苗进度接口
 */
export interface VaccineProgress {
  done: number;
  total: number;
  percentage: number;
}
