import { Router, Request, Response, NextFunction } from 'express';
import { createItem, getItems, getItemById, getNearbyItems, updateItem, deleteItem } from '../controllers/item.controller';
import { authenticate } from '../middleware/auth';
import { upload } from '../middleware/upload';

const router = Router();

router.post('/', authenticate, (req: Request, res: Response, next: NextFunction) => {
  upload.array('photos', 5)(req, res, (err) => {
    if (err) {
      console.error('[MULTER ERROR]', err);
      res.status(400).json({ status: 'fail', data: { photos: err.message } });
      return;
    }
    console.log('[MULTER] Files received:', (req.files as any[])?.length ?? 0);
    console.log('[MULTER] Content-Type:', req.headers['content-type']);
    next();
  });
}, createItem);

router.get('/', getItems);
router.get('/nearby', getNearbyItems);
router.get('/:id', getItemById);
router.put('/:id', authenticate, updateItem);
router.delete('/:id', authenticate, deleteItem);

export default router;
