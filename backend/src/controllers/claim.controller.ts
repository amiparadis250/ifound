import { Response } from 'express';
import prisma from '../config/db';
import { AuthRequest } from '../middleware/auth';
import { createAndPushNotification } from './notification.controller';
import { success, fail, error } from '../utils/jsend';
import { z } from 'zod';

const createClaimSchema = z.object({
  itemId: z.string().uuid(),
  hiddenDetail: z.string().min(1),
  lastLocation: z.string().optional(),
  rewardConfirmed: z.boolean().optional(),
});

export async function createClaim(req: AuthRequest, res: Response) {
  try {
    const data = createClaimSchema.parse(req.body);
    const item = await prisma.item.findUnique({ where: { id: data.itemId } });
    if (!item || item.status !== 'ACTIVE') return fail(res, { itemId: 'Item not found or no longer active' }, 404);
    if (item.userId === req.userId) return fail(res, { itemId: 'Cannot claim your own item' });

    const claim = await prisma.claim.create({
      data: { ...data, claimantId: req.userId! },
      include: { item: { select: { id: true, name: true } } },
    });

    await createAndPushNotification(item.userId, 'CLAIM_RECEIVED', 'New claim on your item', `Someone claims "${item.name}" belongs to them.`, { claimId: claim.id, itemId: item.id });
    success(res, claim, 201);
  } catch (err) {
    if (err instanceof z.ZodError) return fail(res, { validation: err.errors[0].message });
    error(res, 'Failed to create claim');
  }
}

export async function respondToClaim(req: AuthRequest, res: Response) {
  try {
    const id = req.params.id as string;
    const { status } = req.body as { status: 'APPROVED' | 'REJECTED' };

    const claim = await prisma.claim.findUnique({ where: { id }, include: { item: true } });
    if (!claim) return fail(res, { id: 'Claim not found' }, 404);
    if (claim.item.userId !== req.userId) return fail(res, { auth: 'Not authorized' }, 403);

    const updated = await prisma.claim.update({ where: { id }, data: { status } });
    if (status === 'APPROVED') await prisma.item.update({ where: { id: claim.itemId }, data: { status: 'RESOLVED' } });

    await createAndPushNotification(
      claim.claimantId,
      status === 'APPROVED' ? 'CLAIM_APPROVED' : 'CLAIM_REJECTED',
      `Claim ${status.toLowerCase()}`,
      status === 'APPROVED' ? `Your claim for "${claim.item.name}" was approved!` : `Your claim for "${claim.item.name}" was rejected.`,
      { claimId: id, itemId: claim.itemId }
    );
    success(res, updated);
  } catch {
    error(res, 'Failed to respond to claim');
  }
}

export async function getMyClaims(req: AuthRequest, res: Response) {
  try {
    const claims = await prisma.claim.findMany({
      where: { claimantId: req.userId },
      include: { item: { select: { id: true, name: true, photos: true, type: true } } },
      orderBy: { createdAt: 'desc' },
    });
    success(res, claims);
  } catch {
    error(res, 'Failed to fetch claims');
  }
}

export async function getReceivedClaims(req: AuthRequest, res: Response) {
  try {
    const claims = await prisma.claim.findMany({
      where: { item: { userId: req.userId } },
      include: {
        item: { select: { id: true, name: true, photos: true, type: true } },
        claimant: { select: { id: true, name: true, email: true, avatar: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
    success(res, claims);
  } catch {
    error(res, 'Failed to fetch received claims');
  }
}
