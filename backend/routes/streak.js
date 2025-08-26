import {streakController} from '../controllers/streak.js';
import express from 'express';
var router = express.Router();

router.get('/', streakController);

export default router;  