import dotenv from 'dotenv';
import { createApp } from './app.js';
import { prisma } from './prisma.js';

dotenv.config();

const app = createApp();
const port = Number.parseInt(process.env.PORT ?? '4000', 10);

const server = app.listen(port, () => {
  console.log(`SPORT ARENA backend running on http://localhost:${port}`);
});

async function shutdown(signal) {
  console.log(`\n${signal} received, shutting down...`);
  server.close(async () => {
    await prisma.$disconnect();
    process.exit(0);
  });
}

process.on('SIGINT', () => shutdown('SIGINT'));
process.on('SIGTERM', () => shutdown('SIGTERM'));
