import { Baby, Record, RecordType, DiaperRecord, BreastfeedingRecord } from './Types';

export const CURRENT_BABY: Baby = new Baby(
  'baby_001',
  'Tim',
  'male',
  new Date().getTime() - 1000 * 60 * 60 * 24 * 60,
  '#FF9800'
);

export const MOCK_RECORDS: Record[] = [
  new BreastfeedingRecord(
    'rec_001',
    'baby_001',
    new Date().getTime() - 1000 * 60 * 30,
    'Mom',
    'left',
    600
  ),
  new DiaperRecord(
    'rec_002',
    'baby_001',
    new Date().getTime() - 1000 * 60 * 60 * 2,
    'Dad',
    'pee'
  ),
  new Record(
    'rec_003',
    'baby_001',
    RecordType.SLEEP,
    new Date().getTime() - 1000 * 60 * 60 * 5,
    'Mom'
  )
];

// Add endTime to the sleep record manually since constructor didn't include it optional
MOCK_RECORDS[2].endTime = new Date().getTime() - 1000 * 60 * 60 * 3;

export function getRecordsForBaby(babyId: string): Record[] {
  return MOCK_RECORDS.filter(r => r.babyId === babyId).sort((a, b) => b.startTime - a.startTime);
}
