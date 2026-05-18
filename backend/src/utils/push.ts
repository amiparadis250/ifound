import admin from '../config/firebase';
import prisma from '../config/db';

interface PushPayload {
  title: string;
  body: string;
  data?: Record<string, string>;
}

export async function sendPushNotification(userId: string, payload: PushPayload) {
  try {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { fcmToken: true },
    });

    if (!user?.fcmToken) return;

    await admin.messaging().send({
      token: user.fcmToken,
      notification: { title: payload.title, body: payload.body },
      data: payload.data,
    });
  } catch (err) {
    console.error('Push notification failed:', err);
  }
}
