import { Server as HttpServer } from 'http';
import { Server, Socket } from 'socket.io';
import jwt from 'jsonwebtoken';
import prisma from './config/db';
import { sendPushNotification } from './utils/push';

const onlineUsers = new Map<string, string>();
let ioInstance: Server;

export function getIO() {
  return ioInstance;
}

export function setupSocket(httpServer: HttpServer) {
  const io = new Server(httpServer, { cors: { origin: '*' } });
  ioInstance = io;

  io.use((socket, next) => {
    const token = socket.handshake.auth.token;
    if (!token) return next(new Error('Authentication required'));
    try {
      const decoded = jwt.verify(token, process.env.JWT_SECRET!) as { userId: string };
      socket.data.userId = decoded.userId;
      next();
    } catch {
      next(new Error('Invalid token'));
    }
  });

  io.on('connection', (socket: Socket) => {
    const userId = socket.data.userId;
    onlineUsers.set(userId, socket.id);
    socket.join(userId);

    socket.on('send_message', async (data: { receiverId: string; content: string }) => {
      try {
        const message = await prisma.message.create({
          data: { senderId: userId, receiverId: data.receiverId, content: data.content },
          include: { sender: { select: { id: true, name: true, avatar: true } } },
        });
        io.to(data.receiverId).emit('new_message', message);
        socket.emit('message_sent', message);

        if (!onlineUsers.has(data.receiverId)) {
          const sender = await prisma.user.findUnique({ where: { id: userId }, select: { name: true } });
          await sendPushNotification(data.receiverId, { title: sender?.name || 'New message', body: data.content.substring(0, 100), data: { type: 'MESSAGE', senderId: userId } });
        }
      } catch {
        socket.emit('error', { message: 'Failed to send message' });
      }
    });

    socket.on('typing', (data: { receiverId: string }) => io.to(data.receiverId).emit('user_typing', { userId }));
    socket.on('stop_typing', (data: { receiverId: string }) => io.to(data.receiverId).emit('user_stop_typing', { userId }));
    socket.on('mark_read', async (data: { senderId: string }) => {
      await prisma.message.updateMany({ where: { senderId: data.senderId, receiverId: userId, read: false }, data: { read: true } });
      io.to(data.senderId).emit('messages_read', { readBy: userId });
    });

    socket.on('disconnect', () => onlineUsers.delete(userId));
  });

  return io;
}
