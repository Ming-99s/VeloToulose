import { Router } from 'express';
import { Notification } from '../models/Notification.js';
import { requireAuth } from '../middleware/auth.js';
import { HttpError } from '../utils/httpError.js';

// Notifications are created by the server; the app only reads and marks them.
const router = Router();
router.use(requireAuth);

// GET /api/notifications
router.get('/', async (req, res) => {
  res.json(await Notification.find({ userId: req.userId }).sort({ sentAt: -1 }));
});

// PATCH /api/notifications/read-all
router.patch('/read-all', async (req, res) => {
  await Notification.updateMany({ userId: req.userId, isRead: false }, { $set: { isRead: true } });
  res.status(204).end();
});

// PATCH /api/notifications/:id/read
router.patch('/:id/read', async (req, res) => {
  const notification = await Notification.findOneAndUpdate(
    { _id: req.params.id, userId: req.userId },
    { $set: { isRead: true } },
    { new: true },
  );
  if (!notification) throw new HttpError(404, 'Notification not found');
  res.json(notification);
});

export default router;
