import { Router } from 'express';
import { createItem, getItems, getItemById, getNearbyItems } from '../controllers/item.controller';
import { authenticate } from '../middleware/auth';
import { upload } from '../middleware/upload';

const router = Router();

router.post('/', authenticate, upload.array('photos', 5), createItem);
router.get('/', getItems);
router.get('/nearby', getNearbyItems);
router.get('/:id', getItemById);

export default router;
