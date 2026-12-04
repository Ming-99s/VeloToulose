import mongoose from 'mongoose';
import { jsonWithId } from './toJson.js';

const paymentSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  // Same names as lib/core/enum/payment_type.dart
  type: { type: String, required: true, enum: ['unlockFee', 'overtimeFee', 'passPurchase'] },
  amount: { type: Number, required: true },
  createdAt: { type: Date, default: Date.now },
  rideId: { type: String, default: null },
  passId: { type: String, default: null },
});

paymentSchema.set('toJSON', jsonWithId('paymentId'));

export const Payment = mongoose.model('Payment', paymentSchema);
