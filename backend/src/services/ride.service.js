// Booking and returning bikes. Replaces the logic in RideRepositoryMock and the
// unlock-fee / overtime charging done in the Flutter screens and ViewModels.
import { Ride } from '../models/Ride.js';
import { Payment } from '../models/Payment.js';
import { HttpError } from '../utils/httpError.js';
import { takeBike, returnBike } from './station.service.js';
import { findValidPass } from './pass.service.js';
import { rideDurationMinutes, overtimeMinutes, overtimeCost, unlockFee } from './pricing.service.js';
import { notifyUnlockFee, notifyRideReceipt } from './notification.service.js';

export function findActiveRide(userId) {
  return Ride.findOne({ userId, endTime: null });
}

export async function startRide(userId, { bikeId, stationId }) {
  if (!bikeId || !stationId) throw new HttpError(400, 'bikeId and stationId are required');
  if (await findActiveRide(userId)) throw new HttpError(409, 'You already have a ride in progress');

  const hasPass = Boolean(await findValidPass(userId));

  await takeBike(stationId, bikeId); // atomic: throws 409 if someone else took it

  let ride;
  try {
    ride = await Ride.create({
      userId,
      bikeId,
      startStationId: stationId,
      startTime: new Date(),
      hadPassAtStart: hasPass,
    });
  } catch (err) {
    await returnBike(stationId, bikeId).catch(() => {}); // put the bike back
    throw err;
  }

  let payment = null;
  const fee = unlockFee(hasPass);
  if (fee > 0) {
    payment = await Payment.create({ userId, type: 'unlockFee', amount: fee, rideId: ride.id });
    await notifyUnlockFee(payment);
  }

  return { ride, payment };
}

export async function endRide(userId, rideId, { stationId }) {
  if (!stationId) throw new HttpError(400, 'stationId is required');

  const ride = await Ride.findOne({ _id: rideId, userId });
  if (!ride) throw new HttpError(404, 'Ride not found');
  if (ride.endTime) throw new HttpError(409, 'This ride has already ended');

  await returnBike(stationId, ride.bikeId); // atomic: throws 409 if the station is full

  // Mark the ride as ended only if nobody ended it in the meantime.
  const ended = await Ride.findOneAndUpdate(
    { _id: rideId, endTime: null },
    { $set: { endTime: new Date(), endStationId: stationId } },
    { new: true },
  );
  if (!ended) {
    // Lost a race with a second "end" request: undo the bike return.
    await takeBike(stationId, ride.bikeId).catch(() => {});
    throw new HttpError(409, 'This ride has already ended');
  }

  const charge = overtimeCost(ended);
  let payment = null;
  if (charge > 0) {
    payment = await Payment.create({ userId, type: 'overtimeFee', amount: charge, rideId: ended.id });
  }

  await notifyRideReceipt(ended, {
    durationMinutes: rideDurationMinutes(ended),
    overtimeMinutes: overtimeMinutes(ended),
    overtimeCost: charge,
    payment,
  });

  return { ride: ended, payment };
}
