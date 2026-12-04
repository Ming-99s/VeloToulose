// Same stations as StationRepositoryMock._seedStations() in the Flutter app.
import { Station } from '../models/Station.js';

const SEED = [
  { id: '1', name: 'Central Station', lat: 11.492046, lng: 104.943556, total: 10, occupied: 5 },
  { id: '2', name: 'River Park', lat: 11.553, lng: 104.925, total: 8, occupied: 2 },
  { id: '3', name: 'Night Market', lat: 11.558, lng: 104.935, total: 6, occupied: 0 },
];

function buildStation({ id, name, lat, lng, total, occupied }) {
  return {
    _id: id,
    name,
    location: { lat, lng },
    slots: Array.from({ length: total }, (_, i) => ({
      slotId: `${id}_slot_${i + 1}`,
      bikeId: i < occupied ? `bike_${id}_${i + 1}` : null,
    })),
  };
}

export async function seedStationsIfEmpty() {
  if ((await Station.estimatedDocumentCount()) > 0) return;
  await Station.insertMany(SEED.map(buildStation));
  console.log(`Seeded ${SEED.length} stations`);
}

/** Puts every bike back in its original slot. */
export async function resetStations() {
  await Station.deleteMany({});
  await Station.insertMany(SEED.map(buildStation));
}
