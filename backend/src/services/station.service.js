// Moving bikes in and out of slots. Each change is ONE atomic MongoDB update,
// so two users can never take the same bike or the same free slot.
import { Station } from '../models/Station.js';
import { HttpError } from '../utils/httpError.js';

export async function getStationOr404(stationId) {
  const station = await Station.findById(stationId);
  if (!station) throw new HttpError(404, 'Station not found');
  return station;
}

/** Remove a bike from its slot. Fails if the bike is not at that station. */
export async function takeBike(stationId, bikeId) {
  const updated = await Station.findOneAndUpdate(
    { _id: stationId, 'slots.bikeId': bikeId },
    { $set: { 'slots.$.bikeId': null } },
    { new: true },
  );
  if (!updated) {
    await getStationOr404(stationId);
    throw new HttpError(409, 'This bike is no longer available at this station');
  }
  return updated;
}

/** Put a bike into the first free slot. Fails if the station is full. */
export async function returnBike(stationId, bikeId) {
  const updated = await Station.findOneAndUpdate(
    { _id: stationId, 'slots.bikeId': null },
    { $set: { 'slots.$.bikeId': bikeId } },
    { new: true },
  );
  if (!updated) {
    await getStationOr404(stationId);
    throw new HttpError(409, 'This station has no free slot');
  }
  return updated;
}
