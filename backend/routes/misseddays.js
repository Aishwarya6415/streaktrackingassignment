import { missedDaysController } from '../controllers/misseddays.js';
import express from 'express';
var router = express.Router();

router.get('/', missedDaysController);

export default router;