import createError from 'http-errors';
import express from 'express';
import path from 'path';
import cookieParser from 'cookie-parser';
import logger from 'morgan';
import cors from 'cors';

import checkinRouter from './routes/checkin.js';
import streakRouter from './routes/streak.js';
import missedDaysRouter from './routes/misseddays.js';

const app = express();

app.use(logger('dev'));
app.use(express.json());
app.use(cors({
  origin: [/^http:\/\/localhost:\d+$/, /^http:\/\/127\.0\.0\.1:\d+$/], // or your frontend URL
  methods: ['GET', 'POST']}
));
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());
app.use(express.static(path.join(process.cwd(), 'backend', 'public')));

app.use('/check-in', checkinRouter);
app.use('/streak', streakRouter);
app.use('/missed-days', missedDaysRouter);

// catch 404 and forward to error handler
app.use(function(req, res, next) {
  next(createError(404));
});

// error handler
app.use(function(err, req, res, next) {
  res.status(err.status || 500);
  res.json({
    message: err.message,
    error: req.app.get('env') === 'development' ? err : {},
  });
});

export default app;