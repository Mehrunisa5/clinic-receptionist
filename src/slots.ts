export type Interval = { start: Date; end: Date };
export type Window = { startMin: number; endMin: number };

export type SlotInput = {
  date: string;            // YYYY-MM-DD in the clinic's timezone
  timeZone: string;
  work: Window[];          // that weekday's working hours
  breaks: Window[];
  busy: Interval[];        // Google Calendar, database bookings, time off
  durationMin: number;
  bufferMin: number;
  now: Date;
};

const MIN = 60_000;

function offsetMs(at: Date, timeZone: string): number {
  const p = Object.fromEntries(new Intl.DateTimeFormat('en-US', {
    timeZone, hourCycle: 'h23', year: 'numeric', month: '2-digit', day: '2-digit',
    hour: '2-digit', minute: '2-digit', second: '2-digit',
  }).formatToParts(at).map(x => [x.type, x.value]));
  return Date.UTC(+p.year, +p.month - 1, +p.day, +p.hour, +p.minute, +p.second) - at.getTime();
}

function toUtc(date: string, minutes: number, timeZone: string): Date {
  const local = Date.parse(`${date}T00:00:00Z`) + minutes * MIN;
  const guess = local - offsetMs(new Date(local), timeZone);
  return new Date(local - offsetMs(new Date(guess), timeZone));
}

export function availableSlots(i: SlotInput): Interval[] {
  if (i.durationMin <= 0 || i.bufferMin < 0) throw new Error('Invalid duration or buffer');
  const buffer = i.bufferMin * MIN;
  const slots: Interval[] = [];
  for (const w of i.work) {
    for (let m = w.startMin; m + i.durationMin <= w.endMin; m += i.durationMin + i.bufferMin) {
      if (i.breaks.some(b => m < b.endMin && m + i.durationMin > b.startMin)) continue;
      const start = toUtc(i.date, m, i.timeZone);
      const end = new Date(start.getTime() + i.durationMin * MIN);
      if (start <= i.now) continue;
      const clash = i.busy.some(b =>
        start.getTime() < b.end.getTime() + buffer && end.getTime() + buffer > b.start.getTime());
      if (!clash) slots.push({ start, end });
    }
  }
  return slots;
}
