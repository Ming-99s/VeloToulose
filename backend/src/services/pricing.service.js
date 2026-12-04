// All ride price calculations. Replaces Ride.calculateCost in lib/models/ride.dart.
import { UNLOCK_FEE, FREE_MINUTES, OVERTIME_RATE_PER_MINUTE } from '../config/pricing.js';

const round2 = (n) => Math.round(n * 100) / 100;

/** Whole minutes ridden. An in-progress ride counts up to now. */
export function rideDurationMinutes(ride, now = new Date()) {
  const end = ride.endTime ? new Date(ride.endTime) : now;
  return Math.max(0, Math.floor((end - new Date(ride.startTime)) / 60000));
}

export function overtimeMinutes(ride, now) {
  return Math.max(0, rideDurationMinutes(ride, now) - FREE_MINUTES);
}

/** Overtime charge only (what is billed when the ride ends). */
export function overtimeCost(ride, now) {
  return round2(overtimeMinutes(ride, now) * OVERTIME_RATE_PER_MINUTE);
}

/** Unlock fee for a ride: waived if the user had a valid pass when it started. */
export function unlockFee(hadPass) {
  return hadPass ? 0 : UNLOCK_FEE;
}

/** Total price of the ride: unlock fee + overtime. */
export function rideCost(ride, now) {
  return round2(unlockFee(ride.hadPassAtStart) + overtimeCost(ride, now));
}
