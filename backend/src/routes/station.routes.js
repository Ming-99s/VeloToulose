import { Router } from 'express';
import { Station } from '../models/Station.js';
import { getStationOr404 } from '../services/station.service.js';

// Public: guests can browse the map without logging in.
const router = Router();

// GET /api/stations
router.get('/', async (_req, res) => {
  const stations = await Station.find().sort({ _id: 1 });
  res.json(stations);
});

// GET /api/stations/:id
router.get('/:id', async (req, res) => {
  res.json(await getStationOr404(req.params.id));
});

// GET /api/stations/:id/slots
router.get('/:id/slots', async (req, res) => {
  const station = (await getStationOr404(req.params.id)).toJSON();
  res.json(station.slots);
});

// GET /api/stations/:id/bikes  → bikes currently docked at this station
router.get('/:id/bikes', async (req, res) => {
  const station = (await getStationOr404(req.params.id)).toJSON();
  res.json(
    station.slots
      .filter((s) => s.bikeId)
      .map((s) => ({ bikeId: s.bikeId, slotId: s.slotId, stationId: s.stationId, status: 'available' })),
  );
});

export default router;
