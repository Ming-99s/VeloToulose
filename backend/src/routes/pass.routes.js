import { Router } from 'express';
import { PASS_PLANS } from '../config/pricing.js';
import { Pass } from '../models/Pass.js';
import { requireAuth } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';
import { findValidPass, purchasePass } from '../services/pass.service.js';

const router = Router();

// GET /api/passes/plans  (public) → plans to show on the pass selection screen
router.get('/plans', (_req, res) => {
  res.json(Object.values(PASS_PLANS).map(({ validityMs, ...plan }) => plan));
});

router.use(requireAuth);

// GET /api/passes/me  → the user's currently valid pass, or null
router.get('/me', async (req, res) => {
  res.json(await findValidPass(req.userId));
});

// POST /api/passes  { type: 'daily' | 'monthly' | 'annual' }
router.post('/', async (req, res) => {
  const result = await purchasePass(req.userId, req.body?.type);
  res.status(201).json(result);
});

// GET /api/passes/:id
router.get('/:id', async (req, res) => {
  const pass = await Pass.findOne({ _id: req.params.id, userId: req.userId });
  if (!pass) throw new HttpError(404, 'Pass not found');
  res.json(pass);
});

export default router;
