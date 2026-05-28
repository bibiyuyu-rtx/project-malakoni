import { Router } from 'express';
import { pool } from '../db';
import { AuthRequest, requireRole } from '../middleware/auth';

const router = Router();

router.get('/', requireRole('SUPER'), async (req: AuthRequest, res) => {
  const result = await pool.query('SELECT id, username, email, full_name, role, region_code, is_active, created_at FROM users');
  res.json(result.rows);
});

router.get('/me', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  const result = await pool.query('SELECT id, username, email, full_name, role, region_code, whatsapp_number FROM users WHERE id = $1', [req.user.id]);
  res.json(result.rows[0]);
});

export { router as usersRouter };
