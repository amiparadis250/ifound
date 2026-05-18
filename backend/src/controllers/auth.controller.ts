import { Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import prisma from '../config/db';
import { generateToken, AuthRequest } from '../middleware/auth';
import { sendOtpEmail, generateOtp } from '../utils/email';
import { success, fail, error } from '../utils/jsend';
import { z } from 'zod';

const sendCodeSchema = z.object({ email: z.string().email() });
const verifySchema = z.object({ email: z.string().email(), code: z.string().length(6) });

export async function sendCode(req: Request, res: Response) {
  try {
    const { email } = sendCodeSchema.parse(req.body);

    let user = await prisma.user.findUnique({ where: { email } });
    if (!user) {
      const hashedPassword = await bcrypt.hash(email + Date.now(), 10);
      user = await prisma.user.create({
        data: { email, password: hashedPassword, name: email.split('@')[0] },
      });
    }

    const code = generateOtp();
    await prisma.otpCode.create({
      data: { code, userId: user.id, expiresAt: new Date(Date.now() + 10 * 60 * 1000) },
    });

    await sendOtpEmail(email, code);
    success(res, { message: 'Verification code sent to your email' });
  } catch (err) {
    if (err instanceof z.ZodError) return fail(res, { email: err.errors[0].message });
    error(res, 'Failed to send verification code');
  }
}

export async function verifyCode(req: Request, res: Response) {
  try {
    const { email, code } = verifySchema.parse(req.body);

    const user = await prisma.user.findUnique({ where: { email } });
    if (!user) return fail(res, { email: 'User not found' }, 404);

    const otp = await prisma.otpCode.findFirst({
      where: { userId: user.id, code, used: false, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });

    if (!otp) return fail(res, { code: 'Invalid or expired code' });

    await prisma.otpCode.update({ where: { id: otp.id }, data: { used: true } });
    await prisma.user.update({ where: { id: user.id }, data: { verified: true } });

    const token = generateToken(user.id);
    success(res, { token, user: { id: user.id, email: user.email, name: user.name, avatar: user.avatar } });
  } catch (err) {
    if (err instanceof z.ZodError) return fail(res, { validation: err.errors[0].message });
    error(res, 'Verification failed');
  }
}

export async function getMe(req: AuthRequest, res: Response) {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      select: { id: true, email: true, name: true, avatar: true, bio: true, location: true, verified: true, createdAt: true },
    });
    success(res, user);
  } catch {
    error(res, 'Failed to fetch profile');
  }
}
