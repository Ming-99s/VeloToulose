import { PASS_PLANS } from '../config/pricing.js';
import { Pass } from '../models/Pass.js';
import { Payment } from '../models/Payment.js';
import { User } from '../models/User.js';
import { HttpError } from '../utils/httpError.js';
import { notifyPassPurchase } from './notification.service.js';

/** The user's pass that is active and not expired right now, or null. */
export function findValidPass(userId, now = new Date()) {
  return Pass.findOne({
    userId,
    isActive: true,
    startDate: { $lte: now },
    endDate: { $gt: now },
  }).sort({ endDate: -1 });
}

/** Buys a pass. Price and validity come from the server, never from the app. */
export async function purchasePass(userId, type) {
  const plan = PASS_PLANS[type];
  if (!plan) throw new HttpError(400, `Unknown pass type: ${type}`);

  // Only one active pass per user.
  await Pass.updateMany({ userId, isActive: true }, { $set: { isActive: false } });

  const now = new Date();
  const pass = await Pass.create({
    userId,
    type: plan.type,
    startDate: now,
    endDate: new Date(now.getTime() + plan.validityMs),
    price: plan.price,
    isActive: true,
  });

  const payment = await Payment.create({
    userId,
    type: 'passPurchase',
    amount: plan.price,
    passId: pass.id,
  });

  await User.updateOne({ _id: userId }, { $set: { passId: pass.id } });
  await notifyPassPurchase(pass, payment);

  return { pass, payment };
}
