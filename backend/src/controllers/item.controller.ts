import { Request, Response } from 'express';
import prisma from '../config/db';
import { AuthRequest } from '../middleware/auth';
import { uploadToCloudinary } from '../middleware/upload';
import { success, fail, error } from '../utils/jsend';
import { runMatching } from '../utils/matching';
import { z } from 'zod';

const createItemSchema = z.object({
  type: z.enum(['LOST', 'FOUND']),
  name: z.string().min(1),
  description: z.string().min(1),
  category: z.enum(['ELECTRONICS', 'PERSONAL_ITEMS', 'DOCUMENTS', 'KEYS', 'OTHERS']),
  latitude: z.preprocess((v) => Number(v), z.number()),
  longitude: z.preprocess((v) => Number(v), z.number()),
  locationName: z.string(),
  reward: z.preprocess((v) => v ? Number(v) : undefined, z.number().optional()),
  contactPref: z.enum(['IN_APP', 'PHONE']).optional(),
  lostDate: z.string().optional(),
  lostTime: z.string().optional(),
});

export async function createItem(req: AuthRequest, res: Response) {
  try {
    console.log('[CREATE ITEM] Body:', req.body);
    console.log('[CREATE ITEM] Files count:', (req.files as any[])?.length ?? 0);

    const data = createItemSchema.parse(req.body);
    const files = (req.files as Express.Multer.File[]) || [];
    const photos: string[] = [];
    for (const file of files) {
      console.log('[CREATE ITEM] Uploading:', file.originalname, file.size, 'bytes');
      const url = await uploadToCloudinary(file, 'ifound/items');
      console.log('[CREATE ITEM] Uploaded:', url);
      photos.push(url);
    }
    console.log('[CREATE ITEM] Photos array:', photos);

    const item = await prisma.item.create({
      data: { ...data, photos, lostDate: data.lostDate ? new Date(data.lostDate) : null, userId: req.userId! },
      include: { user: { select: { id: true, name: true, avatar: true } } },
    });
    success(res, item, 201);

    // Run matching in background (don't block response)
    runMatching(item.id).catch(console.error);
  } catch (err) {
    if (err instanceof z.ZodError) return fail(res, { validation: err.errors[0].message });
    error(res, 'Failed to create item');
  }
}

export async function getItems(req: Request, res: Response) {
  try {
    const { type, category, lat, lng, radius, search, page = '1', limit = '20' } = req.query;
    const where: any = { status: 'ACTIVE' };
    if (type) where.type = type;
    if (category) where.category = category;
    if (search) {
      where.OR = [
        { name: { contains: search as string, mode: 'insensitive' } },
        { description: { contains: search as string, mode: 'insensitive' } },
      ];
    }

    const skip = (Number(page) - 1) * Number(limit);
    const [items, total] = await Promise.all([
      prisma.item.findMany({
        where, include: { user: { select: { id: true, name: true, avatar: true } } },
        orderBy: { createdAt: 'desc' }, skip, take: Number(limit),
      }),
      prisma.item.count({ where }),
    ]);

    let filtered = items;
    if (lat && lng && radius) {
      filtered = items.filter(item =>
        haversine(Number(lat), Number(lng), item.latitude, item.longitude) <= Number(radius)
      );
    }
    success(res, { items: filtered, total, page: Number(page), limit: Number(limit) });
  } catch {
    error(res, 'Failed to fetch items');
  }
}

export async function getItemById(req: Request, res: Response) {
  try {
    const item = await prisma.item.findUnique({
      where: { id: req.params.id as string },
      include: { user: { select: { id: true, name: true, avatar: true, createdAt: true } }, claims: { select: { id: true, status: true } } },
    });
    if (!item) return fail(res, { id: 'Item not found' }, 404);
    success(res, item);
  } catch {
    error(res, 'Failed to fetch item');
  }
}

export async function getNearbyItems(req: Request, res: Response) {
  try {
    const { lat, lng, radius = '5' } = req.query;
    if (!lat || !lng) return fail(res, { location: 'lat and lng are required' });

    const items = await prisma.item.findMany({
      where: { status: 'ACTIVE' },
      include: { user: { select: { id: true, name: true, avatar: true } } },
    });
    const nearby = items.filter(item => haversine(Number(lat), Number(lng), item.latitude, item.longitude) <= Number(radius));
    success(res, nearby);
  } catch {
    error(res, 'Failed to fetch nearby items');
  }
}

function haversine(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const R = 6371;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export async function updateItem(req: AuthRequest, res: Response) {
  try {
    const id = req.params.id as string;
    const item = await prisma.item.findUnique({ where: { id } });
    if (!item) return fail(res, { id: 'Item not found' }, 404);
    if (item.userId !== req.userId) return fail(res, { auth: 'Not authorized' }, 403);

    const { name, description, category, locationName, latitude, longitude, reward, status } = req.body;
    const updated = await prisma.item.update({
      where: { id },
      data: {
        ...(name && { name }),
        ...(description && { description }),
        ...(category && { category }),
        ...(locationName && { locationName }),
        ...(latitude && { latitude: Number(latitude) }),
        ...(longitude && { longitude: Number(longitude) }),
        ...(reward !== undefined && { reward: reward ? Number(reward) : null }),
        ...(status && { status }),
      },
    });
    success(res, updated);
  } catch {
    error(res, 'Failed to update item');
  }
}

export async function deleteItem(req: AuthRequest, res: Response) {
  try {
    const id = req.params.id as string;
    const item = await prisma.item.findUnique({ where: { id } });
    if (!item) return fail(res, { id: 'Item not found' }, 404);
    if (item.userId !== req.userId) return fail(res, { auth: 'Not authorized' }, 403);

    await prisma.match.deleteMany({ where: { OR: [{ sourceItemId: id }, { matchedItemId: id }] } });
    await prisma.claim.deleteMany({ where: { itemId: id } });
    await prisma.item.delete({ where: { id } });
    success(res, { deleted: true });
  } catch (err) {
    console.error('[DELETE ITEM] Error:', err);
    error(res, 'Failed to delete item');
  }
}
