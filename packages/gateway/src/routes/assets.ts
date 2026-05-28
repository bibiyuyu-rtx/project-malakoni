import { Router } from 'express';
import { pool } from '../db';
import { AuthRequest } from '../middleware/auth';

const router = Router();

router.get('/', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  let query = 'SELECT * FROM v_assets_full';
  const params: any[] = [];
  if (req.user.role === 'ENGINEER' || req.user.role === 'MANAGER') {
    query += ' WHERE unit_code = $1';
    params.push(req.user.region_code);
  }
  const result = await pool.query(query, params);
  res.json(result.rows);
});

router.get('/:id', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  const result = await pool.query('SELECT * FROM v_assets_full WHERE asset_id = $1', [req.params.id]);
  if (result.rows.length === 0) return res.status(404).json({ error: 'Asset not found' });
  const asset = result.rows[0];
  if (req.user.role !== 'SUPER' && asset.unit_code !== req.user.region_code) {
    return res.status(403).json({ error: 'Access denied to this region' });
  }
  res.json(asset);
});

export { router as assetsRouter };
