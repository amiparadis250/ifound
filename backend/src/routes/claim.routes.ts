import { Router } from 'express';
import { createClaim, respondToClaim, getMyClaims, getReceivedClaims } from '../controllers/claim.controller';
import { authenticate } from '../middleware/auth';

const router = Router();

router.post('/', authenticate, createClaim);
router.get('/mine', authenticate, getMyClaims);
router.get('/received', authenticate, getReceivedClaims);
router.patch('/:id/respond', authenticate, respondToClaim);

export default router;
