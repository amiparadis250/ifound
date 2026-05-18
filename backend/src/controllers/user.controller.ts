import { Response } from 'express';
import prisma from '../config/db';
import { AuthRequest } from '../middleware/auth';
import { uploadToCloudinary } from '../middleware/upload';
import { success, fail, error } from '../utils/jsend';
import { z } from 'zod';

const updateProfileSchema = z.object({
  name: z.string().min(1).optional(),
  bio: z.string().optional(),
  location: z.string().optional(),
});

export async function updateProfile(req: AuthRequest, res: Response) {
  try {
    const data = updateProfileSchema.parse(req.body);
    let avatar: string | undefined;
    if (req.file) avatar = await uploadToCloudinary(req.file, 'ifound/avatars');

    const user = await prisma.user.update({
      where: { id: req.userId },
      data: { ...data, ...(avatar && { avatar }) },
      select: { id: true, email: true, name: true, avatar: true, bio: true, location: true },
    });
    success(res, user);
  } catch (err) {
    if (err instanceof z.ZodError) return fail(res, { validation: err.errors[0].message });
    error(res, 'Failed to update profile');
  }
}

export async function getUserStats(req: AuthRequest, res: Response) {
  try {
    const [reported, returned, claims] = await Promise.all([
      prisma.item.count({ where: { userId: req.userId } }),
      prisma.item.count({ where: { userId: req.userId, status: 'RESOLVED' } }),
      prisma.claim.count({ where: { claimantId: req.userId } }),
    ]);
    success(res, { reported, returned, claims });
  } catch {
    error(res, 'Failed to fetch stats');
  }
}

export async function getUserItems(req: AuthRequest, res: Response) {
  try {
    const { type } = req.query;
    const items = await prisma.item.findMany({
      where: { userId: req.userId, ...(type && { type: type as 'LOST' | 'FOUND' }) },
      orderBy: { createdAt: 'desc' },
    });
    success(res, items);
  } catch {
    error(res, 'Failed to fetch items');
  }
}
