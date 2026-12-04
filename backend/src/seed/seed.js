// npm run seed  → reset all stations and bikes to their starting positions.
// Add --all to also delete users, rides, passes, payments and notifications.
import mongoose from 'mongoose';
import { connectDb } from '../config/db.js';
import { resetStations } from './stations.js';

await connectDb();
await resetStations();
console.log('Stations reset');

if (process.argv.includes('--all')) {
  for (const name of ['users', 'rides', 'passes', 'payments', 'notifications']) {
    await mongoose.connection.db.collection(name).deleteMany({});
  }
  console.log('Users, rides, passes, payments and notifications deleted');
}

await mongoose.disconnect();
