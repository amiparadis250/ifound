import { Response } from 'express';
import prisma from '../config/db';
import { AuthRequest } from '../middleware/auth';
import { sendPushNotification } from '../utils/push';
import { getIO } from '../socket';
import { success, fail, error } from '../utils/jsend';

export async function getNotifications(req: AuthRequest, res: Response) {
  try {
    const notifications = await prisma.notification.findMany({
      where: { userId: req.userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
    success(res, notifications);
  } catch {
    error(res, 'Failed to fetch notifications');
  }
}

export async function markAsRead(req: AuthRequest, res: Response) {
  try {
    const id = req.params.id as string;
    await prisma.notification.update({ where: { id, userId: req.userId }, data: { read: true } });
    success(res, { message: 'Marked as read' });
  } catch {
    error(res, 'Failed to mark notification as read');
  }
}

export async function markAllRead(req: AuthRequest, res: Response) {
  try {
    await prisma.notification.updateMany({ where: { userId: req.userId, read: false }, data: { read: true } });
    success(res, { message: 'All notifications marked as read' });
  } catch {
    error(res, 'Failed to mark notifications as read');
  }
}

export async function registerFcmToken(req: AuthRequest, res: Response) {
  try {
    const { fcmToken } = req.body;
    if (!fcmToken) return fail(res, { fcmToken: 'fcmToken is required' });
    await prisma.user.update({ where: { id: req.userId }, data: { fcmToken } });
    success(res, { message: 'Token registered' });
  } catch {
    error(res, 'Failed to register token');
  }
}

export async function createAndPushNotification(
  userId: string,
  type: 'MATCH_FOUND' | 'CLAIM_RECEIVED' | 'CLAIM_APPROVED' | 'CLAIM_REJECTED' | 'MESSAGE',
  title: string,
  body: string,
  data?: Record<string, any>
) {
  const notification = await prisma.notification.create({ data: { type, title, body, userId, data } });

  // Emit real-time socket event
  try {
    const io = getIO();
    io.to(userId).emit('notification', notification);
  } catch (_) {}

  await sendPushNotification(userId, {
    title, body,
    data: data ? Object.fromEntries(Object.entries(data).map(([k, v]) => [k, String(v)])) : undefined,
  });
}
