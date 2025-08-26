import {store} from '../store/store.js';
import { todayStr, addDays, diffDays } from '../utils/utils.js';
import express from 'express';
var router = express.Router();

export const missedDaysController = (req, res) => {
  const today = todayStr();
  const start = addDays(today, -30); 
  const end = addDays(today, -1);    
  const missed = [];

  
  for (let d = start; diffDays(d, end) >= 0; d = addDays(d, 1)) {
    if (!store.checkedDays.has(d)) missed.push(d);
  }

  res.json({
    ok: true,
    windowStart: start,
    windowEnd: end,
    missedDays: missed, 
  });
}