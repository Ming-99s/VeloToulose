import { Router } from 'express';
import { Ride } from '../models/Ride.js';
import { requireAuth } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';
import { startRide, endRide, findActiveRide } from '../services/ride.service.js';

const router = Router();
router.use(requireAuth);

// GET /api/rides  → ride history, newest first
router.get('/', async (req, res) => {
  res.json(await Ride.find({ userId: req.userId }).sort({ startTime: -1 }));
});

// GET /api/rides/active  → the ride in progress, or null
router.get('/active', async (req, res) => {
  res.json(await findActiveRide(req.userId));
});

// POST /api/rides/start  { bikeId, stationId }
// Charges the unlock fee unless the user has a valid pass.
router.post('/start', async (req, res) => {
  const result = await startRide(req.userId, req.body ?? {});
  res.status(201).json(result);
});

// POST /api/rides/:id/end  { stationId }
// Calculates duration and overtime, and charges overtime if any.
router.post('/:id/end', async (req, res) => {
  res.json(await endRide(req.userId, req.params.id, req.body ?? {}));
});

// GET /api/rides/:id
router.get('/:id', async (req, res) => {
  const ride = await Ride.findOne({ _id: req.params.id, userId: req.userId });
  if (!ride) throw new HttpError(404, 'Ride not found');
  res.json(ride);
});

export default router;
