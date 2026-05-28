import { Router } from 'express';
import { pool } from '../db';
import { AuthRequest } from '../middleware/auth';

const router = Router();

router.get('/maintenance', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  let query = `SELECT ml.*, u.full_name as performed_by_name, r.region_name FROM maintenance_logs ml JOIN users u ON ml.performed_by = u.id JOIN regions r ON ml.region_code = r.region_code`;
  const params: any[] = [];
  if (req.user.role !== 'SUPER') {
    query += ' WHERE ml.region_code = $1';
    params.push(req.user.region_code);
  }
  res.json((await pool.query(query, params)).rows);
});

router.get('/faults', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  let query = `SELECT fr.*, u.full_name as reported_by_name, r.region_name FROM fault_reports fr JOIN users u ON fr.reported_by = u.id JOIN regions r ON fr.region_code = r.region_code`;
  const params: any[] = [];
  if (req.user.role !== 'SUPER') {
    query += ' WHERE fr.region_code = $1';
    params.push(req.user.region_code);
  }
  res.json((await pool.query(query, params)).rows);
});

router.get('/monthly', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  const { month, year } = req.query;
  let query = `SELECT DATE_TRUNC('day', created_at) as date, COUNT(*) as total_records FROM maintenance_logs`;
  const params: any[] = [];
  if (req.user.role !== 'SUPER') {
    query += ' WHERE region_code = $1';
    params.push(req.user.region_code);
  }
  if (month && year) {
    query += (params.length ? ' AND ' : ' WHERE ') + `EXTRACT(MONTH FROM created_at) = $${params.length + 1} AND EXTRACT(YEAR FROM created_at) = $${params.length + 2}`;
    params.push(Number(month), Number(year));
  }
  query += ' GROUP BY DATE_TRUNC(\'day\', created_at) ORDER BY date';
  res.json((await pool.query(query, params)).rows);
});

router.get('/projects', async (req: AuthRequest, res) => {
  if (!req.user) return res.status(401).json({ error: 'Not authenticated' });
  let query = `SELECT cp.*, u.full_name as created_by_name, r.region_name FROM construction_projects cp JOIN users u ON cp.created_by = u.id JOIN regions r ON cp.region_code = r.region_code`;
  const params: any[] = [];
  if (req.user.role !== 'SUPER') {
    query += ' WHERE cp.region_code = $1';
    params.push(req.user.region_code);
  }
  res.json((await pool.query(query, params)).rows);
});

export { router as reportsRouter };
