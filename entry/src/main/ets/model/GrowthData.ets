import { Record, RecordType } from '../model/Types';

/**
 * 生长记录扩展类
 */
export class GrowthRecord extends Record {
  weight?: number; // kg
  height?: number; // cm
  headCircumference?: number; // cm

  constructor(id: string, babyId: string, startTime: number, createdBy: string) {
    super(id, babyId, RecordType.GROWTH, startTime, createdBy);
  }

  /**
   * 从 Record 解析生长数据
   */
  static parseFromRecord(record: Record): GrowthRecord | null {
    if (record.type !== RecordType.GROWTH) {
      return null;
    }

    const growthRecord = new GrowthRecord(
      record.id,
      record.babyId,
      record.startTime,
      record.createdBy
    );

    growthRecord.endTime = record.endTime;
    growthRecord.note = record.note;
    growthRecord.isSync = record.isSync;

    // 从 note 字段解析数据
    if (record.note) {
      const parts = record.note.split(' | ');
      parts.forEach(part => {
        if (part.startsWith('体重:')) {
          growthRecord.weight = parseFloat(part.replace('体重:', '').replace('kg', ''));
        } else if (part.startsWith('身高:')) {
          growthRecord.height = parseFloat(part.replace('身高:', '').replace('cm', ''));
        } else if (part.startsWith('头围:')) {
          growthRecord.headCircumference = parseFloat(part.replace('头围:', '').replace('cm', ''));
        }
      });
    }

    return growthRecord;
  }
}

/**
 * 生长标准数据点接口
 */
interface GrowthDataPoint {
  month: number;
  min: number;
  median: number;
  max: number;
}

/**
 * 生长范围接口
 */
export interface GrowthRange {
  min: number;
  max: number;
  median: number;
}

/**
 * WHO 生长标准（简化版）
 * 实际应用应使用完整的 WHO 标准数据表
 */
export class GrowthStandard {
  /**
   * 获取 WHO 标准体重范围 (kg)
   */
  static getWeightRange(monthAge: number, gender: 'male' | 'female'): GrowthRange {
    // 简化的标准值，实际应使用完整的 WHO 数据表
    const maleData: GrowthDataPoint[] = [
      { month: 0, min: 2.5, median: 3.3, max: 4.3 },
      { month: 1, min: 3.4, median: 4.5, max: 5.8 },
      { month: 2, min: 4.3, median: 5.6, max: 7.1 },
      { month: 3, min: 5.0, median: 6.4, max: 8.0 },
      { month: 6, min: 6.4, median: 7.9, max: 9.8 },
      { month: 9, min: 7.1, median: 8.9, max: 11.0 },
      { month: 12, min: 7.7, median: 9.6, max: 12.0 },
      { month: 18, min: 8.8, median: 10.9, max: 13.7 },
      { month: 24, min: 9.7, median: 12.2, max: 15.3 }
    ];

    const femaleData: GrowthDataPoint[] = [
      { month: 0, min: 2.4, median: 3.2, max: 4.2 },
      { month: 1, min: 3.2, median: 4.2, max: 5.5 },
      { month: 2, min: 3.9, median: 5.1, max: 6.6 },
      { month: 3, min: 4.5, median: 5.8, max: 7.5 },
      { month: 6, min: 5.7, median: 7.3, max: 9.3 },
      { month: 9, min: 6.2, median: 8.2, max: 10.5 },
      { month: 12, min: 6.9, median: 8.9, max: 11.5 },
      { month: 18, min: 7.9, median: 10.2, max: 13.2 },
      { month: 24, min: 8.7, median: 11.5, max: 14.8 }
    ];

    const data = gender === 'male' ? maleData : femaleData;
    
    // 找到最接近的月龄数据
    let closest = data[0];
    for (let i = 0; i < data.length; i++) {
      if (Math.abs(data[i].month - monthAge) < Math.abs(closest.month - monthAge)) {
        closest = data[i];
      }
    }

    const result: GrowthRange = {
      min: closest.min,
      max: closest.max,
      median: closest.median
    };
    return result;
  }

  /**
   * 获取 WHO 标准身高范围 (cm)
   */
  static getHeightRange(monthAge: number, gender: 'male' | 'female'): GrowthRange {
    const maleData: GrowthDataPoint[] = [
      { month: 0, min: 46.1, median: 49.9, max: 53.7 },
      { month: 1, min: 50.8, median: 54.7, max: 58.6 },
      { month: 2, min: 54.4, median: 58.4, max: 62.4 },
      { month: 3, min: 57.3, median: 61.4, max: 65.5 },
      { month: 6, min: 63.3, median: 67.6, max: 72.0 },
      { month: 9, min: 67.7, median: 72.0, max: 76.5 },
      { month: 12, min: 71.0, median: 75.7, max: 80.5 },
      { month: 18, min: 76.9, median: 82.3, max: 87.7 },
      { month: 24, min: 81.7, median: 87.8, max: 93.9 }
    ];

    const femaleData: GrowthDataPoint[] = [
      { month: 0, min: 45.4, median: 49.1, max: 52.9 },
      { month: 1, min: 49.8, median: 53.7, max: 57.6 },
      { month: 2, min: 53.0, median: 57.1, max: 61.1 },
      { month: 3, min: 55.6, median: 59.8, max: 64.0 },
      { month: 6, min: 61.2, median: 65.7, max: 70.3 },
      { month: 9, min: 65.3, median: 70.1, max: 75.0 },
      { month: 12, min: 68.9, median: 74.0, max: 79.2 },
      { month: 18, min: 74.9, median: 80.7, max: 86.5 },
      { month: 24, min: 79.9, median: 86.4, max: 92.9 }
    ];

    const data = gender === 'male' ? maleData : femaleData;
    
    let closest = data[0];
    for (let i = 0; i < data.length; i++) {
      if (Math.abs(data[i].month - monthAge) < Math.abs(closest.month - monthAge)) {
        closest = data[i];
      }
    }

    const result: GrowthRange = {
      min: closest.min,
      max: closest.max,
      median: closest.median
    };
    return result;
  }

  /**
   * 获取 WHO 标准头围范围 (cm)
   */
  static getHeadCircumferenceRange(monthAge: number, gender: 'male' | 'female'): GrowthRange {
    const maleData: GrowthDataPoint[] = [
      { month: 0, min: 31.9, median: 34.5, max: 37.3 },
      { month: 1, min: 34.9, median: 37.3, max: 39.9 },
      { month: 2, min: 36.8, median: 39.1, max: 41.5 },
      { month: 3, min: 38.1, median: 40.5, max: 43.0 },
      { month: 6, min: 40.9, median: 43.3, max: 45.8 },
      { month: 9, min: 42.5, median: 45.0, max: 47.5 },
      { month: 12, min: 43.5, median: 46.1, max: 48.6 },
      { month: 18, min: 45.0, median: 47.6, max: 50.2 },
      { month: 24, min: 46.0, median: 48.7, max: 51.4 }
    ];

    const femaleData: GrowthDataPoint[] = [
      { month: 0, min: 31.5, median: 33.9, max: 36.5 },
      { month: 1, min: 34.2, median: 36.5, max: 39.0 },
      { month: 2, min: 35.8, median: 38.3, max: 40.7 },
      { month: 3, min: 37.1, median: 39.5, max: 42.0 },
      { month: 6, min: 39.6, median: 42.2, max: 44.8 },
      { month: 9, min: 41.2, median: 43.8, max: 46.4 },
      { month: 12, min: 42.2, median: 44.9, max: 47.6 },
      { month: 18, min: 43.6, median: 46.4, max: 49.2 },
      { month: 24, min: 44.7, median: 47.5, max: 50.4 }
    ];

    const data = gender === 'male' ? maleData : femaleData;
    
    let closest = data[0];
    for (let i = 0; i < data.length; i++) {
      if (Math.abs(data[i].month - monthAge) < Math.abs(closest.month - monthAge)) {
        closest = data[i];
      }
    }

    const result: GrowthRange = {
      min: closest.min,
      max: closest.max,
      median: closest.median
    };
    return result;
  }

  /**
   * 评估数据是否在正常范围
   */
  static evaluateValue(value: number, range: GrowthRange): 'low' | 'normal' | 'high' {
    if (value < range.min) return 'low';
    if (value > range.max) return 'high';
    return 'normal';
  }

  /**
   * 获取评估文本
   */
  static getEvaluationText(evaluation: 'low' | 'normal' | 'high'): string {
    switch (evaluation) {
      case 'low': return '偏低';
      case 'high': return '偏高';
      default: return '正常';
    }
  }

  /**
   * 获取评估颜色
   */
  static getEvaluationColor(evaluation: 'low' | 'normal' | 'high'): ResourceStr {
    switch (evaluation) {
      case 'low': return $r('app.color.status_alert');
      case 'high': return $r('app.color.status_caution');
      default: return $r('app.color.brand_mint');
    }
  }
}
