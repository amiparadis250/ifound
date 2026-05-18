import { Router } from 'express';
import { getNotifications, markAsRead, markAllRead, registerFcmToken } from '../controllers/notification.controller';
import { authenticate } from '../middleware/auth';

const router = Router();

router.get('/', authenticate, getNotifications);
router.patch('/:id/read', authenticate, markAsRead);
router.patch('/read-all', authenticate, markAllRead);
router.post('/fcm-token', authenticate, registerFcmToken);

export default router;
