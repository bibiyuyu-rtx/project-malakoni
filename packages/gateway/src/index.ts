import express from 'express';
import cors from 'cors';
import { createServer } from 'http';
import { WebSocketServer } from 'ws';
import { authRouter } from './routes/auth';
import { usersRouter } from './routes/users';
import { assetsRouter } from './routes/assets';
import { approvalsRouter } from './routes/approvals';
import { reportsRouter } from './routes/reports';
import { mcpRouter } from './routes/mcp';
import { authMiddleware } from './middleware/auth';
import { errorHandler } from './middleware/errorHandler';
import { logger } from './utils/logger';

const app = express();
const server = createServer(app);
const wss = new WebSocketServer({ server });

const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Health check (no auth)
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Routes
app.use('/api/auth', authRouter);
app.use('/api/users', authMiddleware, usersRouter);
app.use('/api/assets', authMiddleware, assetsRouter);
app.use('/api/approvals', authMiddleware, approvalsRouter);
app.use('/api/reports', authMiddleware, reportsRouter);
app.use('/api/mcp', mcpRouter);

// MCP WebSocket endpoint
wss.on('connection', (ws, req) => {
  const url = new URL(req.url || '', `http://${req.headers.host}`);
  const token = url.searchParams.get('token');
  
  if (!token) {
    ws.close(4001, 'Authentication required');
    return;
  }
  
  // Verify token and attach user context
  ws.on('message', (data) => {
    // Handle MCP protocol messages
    try {
      const message = JSON.parse(data.toString());
      ws.send(JSON.stringify({ echo: message }));
    } catch {
      ws.send(JSON.stringify({ error: 'Invalid JSON' }));
    }
  });
  
  ws.on('close', () => {
    logger.info('MCP client disconnected');
  });
});

// Error handler
app.use(errorHandler);

server.listen(PORT, () => {
  logger.info(`Gateway running on port ${PORT}`);
});
