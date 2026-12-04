
import { Router } from 'express';
import bcrypt from 'bcryptjs';
import { User } from '../models/User.js';
import { signToken } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';

const router = Router();

// POST /api/auth/register  { firstName, lastName, email, password }
router.post('/register', async (req, res) => {
  const { firstName, lastName, email, password } = req.body ?? {};
  if (!firstName || !lastName || !email || !password) {
    throw new HttpError(400, 'firstName, lastName, email and password are required');
  }
  if (password.length < 6) throw new HttpError(400, 'Password must be at least 6 characters');

  const normalized = String(email).toLowerCase().trim();
  if (await User.exists({ email: normalized })) {
    throw new HttpError(409, 'An account with this email already exists');
  }

  const user = await User.create({
    firstName,
    lastName,
    email: normalized,
    passwordHash: await bcrypt.hash(password, 10),
  });
  res.status(201).json({ token: signToken(user.id), user });
});

// POST /api/auth/login  { email, password }
router.post('/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  if (!email || !password) throw new HttpError(400, 'email and password are required');

  const user = await User.findOne({ email: String(email).toLowerCase().trim() });
  if (!user) throw new HttpError(401, 'No account found with this email');
  if (!(await bcrypt.compare(password, user.passwordHash))) {
    throw new HttpError(401, 'Incorrect password');
  }
  res.json({ token: signToken(user.id), user });
});

export default router;
