import { Notification } from '../models/Notification.js';

const euro = (n) => `€${n.toFixed(2)}`;

export function notifyUnlockFee(payment) {
  return Notification.create({
    userId: payment.userId,
    type: 'unlock_fee',
    message: `Unlock fee of ${euro(payment.amount)} charged. Enjoy your ride!`,
    rideId: payment.rideId,
    paymentId: payment.id,
  });
}

export function notifyPassPurchase(pass, payment) {
  return Notification.create({
    userId: pass.userId,
    type: 'pass_purchase',
    message: `You purchased a ${pass.type} pass for ${euro(pass.price)}.`,
    paymentId: payment.id,
  });
}

export function notifyRideReceipt(ride, { durationMinutes, overtimeMinutes, overtimeCost, payment }) {
  let message;
  if (overtimeMinutes > 0) {
    message =
      `Ride completed in ${durationMinutes}min. ` +
      `Overtime: ${overtimeMinutes}min x €0.05 = ${euro(overtimeCost)}`;
  } else if (ride.hadPassAtStart) {
    message = `Ride completed in ${durationMinutes}min. Covered by your pass!`;
  } else {
    message = `Ride completed in ${durationMinutes}min. No overtime charge.`;
  }
  return Notification.create({
    userId: ride.userId,
    type: 'ride_receipt',
    message,
    rideId: ride.id,
    paymentId: payment?.id ?? null,
  });
}
