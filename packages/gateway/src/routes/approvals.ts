import { Router } from 'express';
import { pool } from '../db';
import { AuthRequest, requireRole } from '../middleware/auth';

const router = Router();

router.get('/', requireRole('MANAGER', 'SUPER'), async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  let query = 'SELECT * FROM v_pending_approvals';
  const params: any[] = [];
  if (req.user.role === 'MANAGER') {
    query += ' WHERE region_code = $1';
    params.push(req.user.region_code);
  }
  const result = await pool.query(query, params);
  res.json(result.rows);
});

router.post('/:id/approve', requireRole('MANAGER', 'SUPER'), async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  const approval = await pool.query('SELECT * FROM approval_queue WHERE id = $1', [req.params.id]);
  if (approval.rows.length === 0) return res.status(404).json({ error: 'Request not found' });
  const approvalData = approval.rows[0];
  if (req.user.role === 'MANAGER' && approvalData.region_code !== req.user.region_code) {
    return res.status(403).json({ error: 'Can only approve requests in your region' });
  }
  await pool.query('UPDATE approval_queue SET status = $1, reviewed_by = $2, reviewed_at = NOW() WHERE id = $3', ['approved', req.user.id, req.params.id]);
  res.json({ success: true, message: 'Request approved' });
});

router.post('/:id/reject', requireRole('MANAGER', 'SUPER'), async (req: AuthRequest, res) => {
  await pool.query('UPDATE approval_queue SET status = $1, reviewed_by = $2, reviewed_at = NOW(), review_notes = $3 WHERE id = $4', ['rejected', req.user!.id, req.body.reason, req.params.id]);
  res.json({ success: true, message: 'Request rejected' });
});

export { router as approvalsRouter };
