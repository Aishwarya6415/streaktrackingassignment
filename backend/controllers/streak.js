import {store} from '../store/store.js';
import { computeCurrentStreak } from '../utils/utils.js';


export const streakController = (req, res) => {
  const current = computeCurrentStreak();
  res.json({
    ok: true,
    currentStreak: current,
    longestStreak: store.longestStreak,
    lastCheckIn: store.lastCheckIn, 
  });
}

