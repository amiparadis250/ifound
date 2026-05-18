import { Router } from 'express';
import { sendCode, verifyCode, getMe } from '../controllers/auth.controller';
import { authenticate } from '../middleware/auth';

const router = Router();

/** @swagger tags: [Auth] */
router.post('/send-code', sendCode);
router.post('/verify-code', verifyCode);
router.get('/me', authenticate, getMe);

export default router;
