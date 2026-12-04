import mongoose from 'mongoose';
import { jsonWithId } from './toJson.js';
import { rideDurationMinutes, rideCost } from '../services/pricing.service.js';

const rideSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  bikeId: { type: String, required: true },
  startStationId: { type: String, required: true },
  endStationId: { type: String, default: null }, // null = ride in progress
  startTime: { type: Date, required: true },
  endTime: { type: Date, default: null }, // null = ride in progress
  hadPassAtStart: { type: Boolean, default: false },
});

// Computed on the server and sent with every ride, so the app only displays them.
rideSchema.set(
  'toJSON',
  jsonWithId('rideId', (ret) => {
    ret.durationMinutes = rideDurationMinutes(ret);
    ret.cost = rideCost(ret);
    ret.isInProgress = ret.endTime == null;
  }),
);

export const Ride = mongoose.model('Ride', rideSchema);
