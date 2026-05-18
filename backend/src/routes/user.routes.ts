import { Router } from 'express';
import { updateProfile, getUserStats, getUserItems } from '../controllers/user.controller';
import { authenticate } from '../middleware/auth';
import { upload } from '../middleware/upload';

const router = Router();

router.put('/profile', authenticate, upload.single('avatar'), updateProfile);
router.get('/stats', authenticate, getUserStats);
router.get('/items', authenticate, getUserItems);

export default router;
