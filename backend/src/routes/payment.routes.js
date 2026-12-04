import { Router } from 'express';
import { Payment } from '../models/Payment.js';
import { requireAuth } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';

// Read-only: payments are only created by the server (rides and pass purchases).
const router = Router();
router.use(requireAuth);

// GET /api/payments
router.get('/', async (req, res) => {
  res.json(await Payment.find({ userId: req.userId }).sort({ createdAt: -1 }));
});

// GET /api/payments/:id
router.get('/:id', async (req, res) => {
  const payment = await Payment.findOne({ _id: req.params.id, userId: req.userId });
  if (!payment) throw new HttpError(404, 'Payment not found');
  res.json(payment);
});

export default router;
