import { Response } from 'express';
import prisma from '../config/db';
import { AuthRequest } from '../middleware/auth';
import { success, error } from '../utils/jsend';

export async function getConversations(req: AuthRequest, res: Response) {
  try {
    const messages = await prisma.message.findMany({
      where: { OR: [{ senderId: req.userId }, { receiverId: req.userId }] },
      orderBy: { createdAt: 'desc' },
      include: {
        sender: { select: { id: true, name: true, avatar: true } },
        receiver: { select: { id: true, name: true, avatar: true } },
      },
    });

    const convMap = new Map<string, typeof messages[0]>();
    for (const msg of messages) {
      const partnerId = msg.senderId === req.userId ? msg.receiverId : msg.senderId;
      if (!convMap.has(partnerId)) convMap.set(partnerId, msg);
    }

    const conversations = Array.from(convMap.entries()).map(([partnerId, lastMsg]) => ({
      partnerId,
      partner: lastMsg.senderId === req.userId ? lastMsg.receiver : lastMsg.sender,
      lastMessage: lastMsg.content,
      lastMessageAt: lastMsg.createdAt,
      unread: lastMsg.receiverId === req.userId && !lastMsg.read,
    }));
    success(res, conversations);
  } catch {
    error(res, 'Failed to fetch conversations');
  }
}

export async function getMessages(req: AuthRequest, res: Response) {
  try {
    const partnerId = req.params.partnerId as string;
    const messages = await prisma.message.findMany({
      where: { OR: [{ senderId: req.userId, receiverId: partnerId }, { senderId: partnerId, receiverId: req.userId }] },
      orderBy: { createdAt: 'asc' },
    });
    await prisma.message.updateMany({ where: { senderId: partnerId, receiverId: req.userId, read: false }, data: { read: true } });
    success(res, messages);
  } catch {
    error(res, 'Failed to fetch messages');
  }
}

export async function sendMessage(req: AuthRequest, res: Response) {
  try {
    const { receiverId, content } = req.body;
    const message = await prisma.message.create({ data: { senderId: req.userId!, receiverId, content } });
    await prisma.notification.create({ data: { type: 'MESSAGE', title: 'New message', body: content.substring(0, 100), userId: receiverId, data: { senderId: req.userId } } });
    success(res, message, 201);
  } catch {
    error(res, 'Failed to send message');
  }
}
