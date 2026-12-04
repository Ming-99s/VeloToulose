import mongoose from 'mongoose';
import { jsonWithId } from './toJson.js';

const passSchema = new mongoose.Schema({
  userId: { type: String, required: true, index: true },
  type: { type: String, required: true, enum: ['daily', 'monthly', 'annual'] },
  startDate: { type: Date, required: true },
  endDate: { type: Date, required: true },
  price: { type: Number, required: true },
  isActive: { type: Boolean, default: true },
});

passSchema.set(
  'toJSON',
  jsonWithId('passId', (ret) => {
    const now = Date.now();
    ret.isValid = ret.isActive && ret.startDate <= now && now < ret.endDate;
  }),
);

export const Pass = mongoose.model('Pass', passSchema);
