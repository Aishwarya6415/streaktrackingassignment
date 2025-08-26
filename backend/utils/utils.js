
import { store } from '../store/store.js';
const todayStr = () => new Date().toISOString().slice(0, 10); 
const toDate = (yyyyMmDd) => new Date(yyyyMmDd + 'T00:00:00.000Z');
const addDays = (yyyyMmDd, n) => {
  const d = toDate(yyyyMmDd);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
};
const diffDays = (a, b) => {

  const ms = toDate(a) - toDate(b);
  return Math.round(ms / (1000 * 60 * 60 * 24));
};


function computeCurrentStreak() {
  if (!store.lastCheckIn) return 0;
  let streak = 1;
  let cursor = store.lastCheckIn;
  while (true) {
    const prev = addDays(cursor, -1);
    if (store.checkedDays.has(prev)) {
      streak += 1;
      cursor = prev;
    } else {
      break;
    }
  }
  return streak;
}
export {todayStr, toDate, addDays, diffDays, computeCurrentStreak};