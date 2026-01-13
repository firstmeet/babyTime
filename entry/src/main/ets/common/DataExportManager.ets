import { Record, Baby } from '../model/Types';
import { RecordRepository } from '../model/RecordRepository';
import { BabyRepository } from '../model/BabyRepository';
import fs from '@ohos.file.fs';
import { BusinessError } from '@kit.BasicServicesKit';

/**
 * 导出数据接口
 */
interface ExportData {
  exportTime: string;
  version: string;
  baby: BabyInfo;
  records: RecordInfo[];
  statistics: StatisticsInfo;
}

/**
 * 宝宝信息接口
 */
interface BabyInfo {
  id: string;
  name: string;
  gender: string;
  birthDate: number;
  themeColor: string;
}

/**
 * 记录信息接口
 */
interface RecordInfo {
  id: string;
  type: number;
  startTime: number;
  endTime?: number;
  note?: string;
  createdBy: string;
}

/**
 * 统计信息接口
 */
interface StatisticsInfo {
  totalRecords: number;
  startDate: number;
  endDate: number;
}

export class DataExportManager {
  private static instance: DataExportManager;

  private constructor() {}

  public static getInstance(): DataExportManager {
    if (!DataExportManager.instance) {
      DataExportManager.instance = new DataExportManager();
    }
    return DataExportManager.instance;
  }

  /**
   * 导出宝宝的所有记录为 JSON 格式
   */
  public async exportBabyData(babyId: string): Promise<string> {
    try {
      const babyRepo = BabyRepository.getInstance();
      const recordRepo = RecordRepository.getInstance();

      const baby = await babyRepo.getBabyById(babyId);
      const records = await recordRepo.getRecordsByBabyId(babyId);

      const babyInfo: BabyInfo = {
        id: baby?.id || '',
        name: baby?.name || '',
        gender: baby?.gender || 'male',
        birthDate: baby?.birthDate || 0,
        themeColor: baby?.themeColor || '#FFD3B6'
      };

      const recordInfos: RecordInfo[] = records.map(r => {
        const info: RecordInfo = {
          id: r.id,
          type: r.type,
          startTime: r.startTime,
          endTime: r.endTime,
          note: r.note,
          createdBy: r.createdBy
        };
        return info;
      });

      const stats: StatisticsInfo = {
        totalRecords: records.length,
        startDate: records.length > 0 ? records[records.length - 1].startTime : 0,
        endDate: records.length > 0 ? records[0].startTime : 0
      };

      const exportData: ExportData = {
        exportTime: new Date().toISOString(),
        version: '1.0.0',
        baby: babyInfo,
        records: recordInfos,
        statistics: stats
      };

      return JSON.stringify(exportData, null, 2);
    } catch (error) {
      console.error('[DataExportManager] Failed to export data:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 生成数据报告（文本格式）
   */
  public async generateReport(babyId: string): Promise<string> {
    try {
      const babyRepo = BabyRepository.getInstance();
      const recordRepo = RecordRepository.getInstance();

      const baby = await babyRepo.getBabyById(babyId);
      const records = await recordRepo.getRecordsByBabyId(babyId);

      if (!baby) {
        throw new Error('Baby not found');
      }

      const monthAge = Math.floor((Date.now() - baby.birthDate) / (1000 * 60 * 60 * 24 * 30));
      const dayAge = Math.floor((Date.now() - baby.birthDate) / (1000 * 60 * 60 * 24));

      let report = `
========================================
      萌宝食光 - 宝宝成长报告
========================================

宝宝信息：
  姓名：${baby.name}
  性别：${baby.gender === 'male' ? '男宝' : '女宝'}
  出生日期：${new Date(baby.birthDate).toLocaleDateString()}
  当前月龄：${monthAge}个月${dayAge % 30}天

记录统计（共 ${records.length} 条）：
  开始记录：${records.length > 0 ? new Date(records[records.length - 1].startTime).toLocaleDateString() : '无'}
  最后记录：${records.length > 0 ? new Date(records[0].startTime).toLocaleDateString() : '无'}

导出时间：${new Date().toLocaleString()}
========================================
`;

      return report;
    } catch (error) {
      console.error('[DataExportManager] Failed to generate report:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }

  /**
   * 保存数据到文件
   */
  public async saveToFile(content: string, fileName: string, context: Context): Promise<string> {
    try {
      const cacheDir = context.cacheDir;
      const filePath = `${cacheDir}/${fileName}`;

      const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, content);
      fs.closeSync(file);

      console.info('[DataExportManager] File saved to:', filePath);
      return filePath;
    } catch (error) {
      const err = error as BusinessError;
      console.error('[DataExportManager] Failed to save file:', JSON.stringify(err));
      throw new Error(JSON.stringify(err));
    }
  }

  /**
   * 计算数据统计
   */
  public async getDataStatistics(babyId: string): Promise<DataStatistics> {
    try {
      const recordRepo = RecordRepository.getInstance();
      const records = await recordRepo.getRecordsByBabyId(babyId);

      const byType = new Map<number, number>();
      records.forEach(r => {
        const count = byType.get(r.type) || 0;
        byType.set(r.type, count + 1);
      });

      const stats: DataStatistics = {
        total: records.length,
        synced: records.filter(r => r.isSync === 1).length,
        unsynced: records.filter(r => r.isSync === 0).length,
        byType: byType
      };

      return stats;
    } catch (error) {
      console.error('[DataExportManager] Failed to get statistics:', JSON.stringify(error));
      throw new Error(JSON.stringify(error));
    }
  }
}

/**
 * 数据统计接口
 */
export interface DataStatistics {
  total: number;
  synced: number;
  unsynced: number;
  byType: Map<number, number>;
}
