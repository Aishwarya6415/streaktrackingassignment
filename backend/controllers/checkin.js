import { store } from '../store/store.js';
import { todayStr, computeCurrentStreak } from '../utils/utils.js';

export const checkinController = (req, res) => {
  const today = req.body.timestamp ? req.body.timestamp : todayStr();
  const already = store.checkedDays.has(today);

  if (!already) {
    store.checkedDays.add(today);
    store.lastCheckIn = today;
    const current = computeCurrentStreak();
    if (current > store.longestStreak) store.longestStreak = current;

    return res.json({
      ok: true,
      message: 'Check-in recorded for today.',
      currentStreak: current,
      longestStreak: store.longestStreak,
      lastCheckIn: store.lastCheckIn,
    });
  } else {
    
    const current = computeCurrentStreak();
    return res.json({
      ok: true,
      message: 'Already checked in today.',
      currentStreak: current,
      longestStreak: store.longestStreak,
      lastCheckIn: store.lastCheckIn,
    });
  }
}
