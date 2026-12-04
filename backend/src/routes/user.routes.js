import { Router } from 'express';
import { User } from '../models/User.js';
import { requireAuth } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';

const router = Router();
router.use(requireAuth);

// GET /api/users/me
router.get('/me', async (req, res) => {
  const user = await User.findById(req.userId);
  if (!user) throw new HttpError(404, 'User not found');
  res.json(user);
});

// PATCH /api/users/me  { firstName?, lastName? }
router.patch('/me', async (req, res) => {
  const { firstName, lastName } = req.body ?? {};
  const update = {};
  if (firstName) update.firstName = firstName;
  if (lastName) update.lastName = lastName;
  const user = await User.findByIdAndUpdate(req.userId, { $set: update }, { new: true, runValidators: true });
  if (!user) throw new HttpError(404, 'User not found');
  res.json(user);
});

export default router;
