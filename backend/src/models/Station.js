import mongoose from 'mongoose';

// Slots are embedded in the station so a bike can be taken from or returned to
// a slot with a single atomic update (see services/station.service.js).
const slotSchema = new mongoose.Schema(
  {
    slotId: { type: String, required: true },
    bikeId: { type: String, default: null }, // null = empty slot
  },
  { _id: false },
);

const stationSchema = new mongoose.Schema({
  _id: { type: String }, // e.g. '1', '2', '3' — same ids as the Flutter mock
  name: { type: String, required: true },
  location: {
    lat: { type: Number, required: true },
    lng: { type: Number, required: true },
  },
  slots: { type: [slotSchema], default: [] },
});

stationSchema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    const stationId = String(ret._id);
    delete ret._id;
    const slots = ret.slots.map((s) => ({
      slotId: s.slotId,
      stationId,
      bikeId: s.bikeId ?? null,
      status: s.bikeId ? 'occupied' : 'free',
    }));
    return {
      stationId,
      name: ret.name,
      location: ret.location,
      capacity: slots.length,
      availableBikes: slots.filter((s) => s.bikeId).length,
      freeSlots: slots.filter((s) => !s.bikeId).length,
      slots,
    };
  },
});

export const Station = mongoose.model('Station', stationSchema);
