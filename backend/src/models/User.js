import mongoose from 'mongoose';
import { jsonWithId } from './toJson.js';

const userSchema = new mongoose.Schema(
  {
    firstName: { type: String, required: true, trim: true },
    lastName: { type: String, required: true, trim: true },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    passwordHash: { type: String, required: true },
    passId: { type: String, default: null },
  },
  { timestamps: true },
);

userSchema.set(
  'toJSON',
  jsonWithId('userId', (ret) => {
    delete ret.passwordHash; // never send the password hash to the client
  }),
);

export const User = mongoose.model('User', userSchema);
