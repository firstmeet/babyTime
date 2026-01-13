
// 1:母乳, 2:瓶喂, 3:尿布, 4:睡眠, 5:医疗, 6:生长, 7:疫苗
export enum RecordType {
  BREASTFEEDING = 1,
  BOTTLE = 2,
  DIAPER = 3,
  SLEEP = 4,
  MEDICINE = 5,
  GROWTH = 6,
  VACCINE = 7
}

export interface TimerState {
  isActive: boolean;
  side: 'left' | 'right' | 'none';
  startTime: number; // Timestamp of when the *current segment* started
  accumulatedLeft: number; // Total seconds before current segment
  accumulatedRight: number; // Total seconds before current segment
}

@Observed
export class Baby {
  id: string;
  name: string;
  gender: 'male' | 'female';
  birthDate: number; // Timestamp
  themeColor: string;
  avatarUrl?: string;

  constructor(id: string, name: string, gender: 'male' | 'female', birthDate: number, themeColor: string) {
    this.id = id;
    this.name = name;
    this.gender = gender;
    this.birthDate = birthDate;
    this.themeColor = themeColor;
  }
}

@Observed
export class Record {
  id: string; // log_id
  babyId: string;
  type: RecordType;
  startTime: number; // start_time
  endTime?: number; // end_time
  note?: string;
  createdBy: string; // Member Name
  isSync: number; // 0:未上传, 1:已上传

  constructor(id: string, babyId: string, type: RecordType, startTime: number, createdBy: string) {
    this.id = id;
    this.babyId = babyId;
    this.type = type;
    this.startTime = startTime;
    this.createdBy = createdBy;
    this.isSync = 0;
  }
}

export class BreastfeedingRecord extends Record {
  side: 'left' | 'right';
  duration: number; // seconds
  sideIndex: number; // 0:L, 1:R (Mapped from side)

  constructor(id: string, babyId: string, startTime: number, createdBy: string, side: 'left' | 'right', duration: number) {
    super(id, babyId, RecordType.BREASTFEEDING, startTime, createdBy);
    this.side = side;
    this.sideIndex = side === 'left' ? 0 : 1;
    this.duration = duration;
  }
}

export class BottleRecord extends Record {
  amount: number; // ml
  formulaBrand?: string;

  constructor(id: string, babyId: string, startTime: number, createdBy: string, amount: number) {
    super(id, babyId, RecordType.BOTTLE, startTime, createdBy);
    this.amount = amount;
  }
}

export class DiaperRecord extends Record {
  diaperType: 'pee' | 'poop' | 'mixed';
  color?: string;
  texture?: 'watery' | 'pasty' | 'hard';

  constructor(id: string, babyId: string, startTime: number, createdBy: string, diaperType: 'pee' | 'poop' | 'mixed') {
    super(id, babyId, RecordType.DIAPER, startTime, createdBy);
    this.diaperType = diaperType;
  }
}
