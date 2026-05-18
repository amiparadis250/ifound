import { Resend } from 'resend';

const resend = new Resend(process.env.RESEND_API_KEY);

export async function sendOtpEmail(email: string, code: string) {
  await resend.emails.send({
    from: process.env.FROM_EMAIL!,
    to: email,
    subject: 'Your iFound Verification Code',
    html: `
      <div style="font-family: sans-serif; padding: 20px;">
        <h2>Your verification code</h2>
        <p style="font-size: 32px; font-weight: bold; color: #E53935; letter-spacing: 4px;">${code}</p>
        <p>This code expires in 10 minutes.</p>
      </div>
    `,
  });
}

export function generateOtp(): string {
  return Math.floor(100000 + Math.random() * 900000).toString();
}
