import cors from 'cors';
import express from 'express';
import morgan from 'morgan';

import authRouter from './routes/auth.js';
import eventsRouter from './routes/events.js';
import healthRouter from './routes/health.js';
import profileRouter from './routes/profile.js';
import ticketsRouter from './routes/tickets.js';
import { errorHandler } from './middleware/errorHandler.js';

export function createApp() {
  const app = express();

  app.use(cors());
  app.use(express.json());
  app.use(morgan('dev'));

  app.use('/api/health', healthRouter);
  app.use('/api/auth', authRouter);
  app.use('/api/events', eventsRouter);
  app.use('/api/tickets', ticketsRouter);
  app.use('/api/profile', profileRouter);

  app.use(errorHandler);

  return app;
}
