import { checkinController } from '../controllers/checkin.js';
import express from 'express';
var router = express.Router();

router.post('/', checkinController);

export default router;
