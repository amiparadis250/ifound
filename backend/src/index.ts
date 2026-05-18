import express from 'express';
import { createServer } from 'http';
import cors from 'cors';
import dotenv from 'dotenv';
import swaggerUi from 'swagger-ui-express';

import authRoutes from './routes/auth.routes';
import userRoutes from './routes/user.routes';
import itemRoutes from './routes/item.routes';
import claimRoutes from './routes/claim.routes';
import messageRoutes from './routes/message.routes';
import notificationRoutes from './routes/notification.routes';
import { setupSocket } from './socket';
import { swaggerSpec } from './config/swagger';

dotenv.config();

const app = express();
const httpServer = createServer(app);
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Swagger
app.use('/api/docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/items', itemRoutes);
app.use('/api/claims', claimRoutes);
app.use('/api/messages', messageRoutes);
app.use('/api/notifications', notificationRoutes);

// Health
app.get('/api/health', (_req, res) => {
  res.json({ status: 'success', data: { message: 'iFound API is running', timestamp: new Date().toISOString() } });
});

// Socket.IO
setupSocket(httpServer);

httpServer.listen(PORT, () => {
  console.log(`🚀 iFound API running on http://localhost:${PORT}`);
  console.log(`📚 Swagger docs at http://localhost:${PORT}/api/docs`);
  console.log(`🔌 Socket.IO ready for real-time messaging`);
});

export default app;
