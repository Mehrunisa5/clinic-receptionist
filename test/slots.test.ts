import { test } from 'node:test';
import assert from 'node:assert/strict';
import { availableSlots, type SlotInput } from '../src/slots.ts';

const at = (t: string) => new Date(`2026-12-14T${t}:00+05:00`);
const base: SlotInput = {
  date: '2026-12-14', timeZone: 'Asia/Karachi', work: [{ startMin: 600, endMin: 720 }],
  breaks: [], busy: [], durationMin: 30, bufferMin: 0, now: at('08:00'),
};
const starts = (o: Partial<SlotInput> = {}) =>
  availableSlots({ ...base, ...o }).map(s => s.start.toISOString().slice(11, 16));

test('uses clinic timezone', () => assert.deepEqual(starts(), ['05:00', '05:30', '06:00', '06:30']));
test('skips breaks', () =>
  assert.deepEqual(starts({ breaks: [{ startMin: 630, endMin: 660 }] }), ['05:00', '06:00', '06:30']));
test('skips busy time', () =>
  assert.deepEqual(starts({ busy: [{ start: at('10:15'), end: at('10:45') }] }), ['06:00', '06:30']));
test('fully booked gives nothing', () =>
  assert.deepEqual(starts({ busy: [{ start: at('09:00'), end: at('13:00') }] }), []));
test('no past slots', () => assert.deepEqual(starts({ now: at('11:00') }), ['06:30']));
test('keeps buffer around events', () =>
  assert.deepEqual(starts({ bufferMin: 10, busy: [{ start: at('10:30'), end: at('11:00') }] }), ['06:20']));
