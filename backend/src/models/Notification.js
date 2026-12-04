import mongoose from 'mongoose';
import { jsonWithId } from './toJson.js';

const notificationSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  // Same strings as NotificationType.toJson() in lib/core/enum/notification_type.dart
  type: {
    type: String,
    required: true,
    enum: ['unlock_fee', 'overtime_fee', 'pass_purchase', 'ride_receipt'],
  },
  message: { type: String, required: true },
  sentAt: { type: Date, default: Date.now },
  isRead: { type: Boolean, default: false },
  rideId: { type: String, default: null },
  paymentId: { type: String, default: null },
});

notificationSchema.set('toJSON', jsonWithId('notificationId'));

export const Notification = mongoose.model('Notification', notificationSchema);
