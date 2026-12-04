import { createApp } from './app.js';
import { connectDb } from './config/db.js';
import { seedStationsIfEmpty } from './seed/stations.js';

if (!process.env.JWT_SECRET) {
  console.error('JWT_SECRET is not set. Copy .env.example to .env and fill it in.');
  process.exit(1);
}

await connectDb();
await seedStationsIfEmpty();

const port = Number(process.env.PORT) || 3000;
// 0.0.0.0 so a phone or emulator on the same network can reach it.
createApp().listen(port, '0.0.0.0', () => {
  console.log(`API running on http://localhost:${port}/api`);
});
