# Skill: Generate Operations Report

## Description
Generates monthly operations report showing maintenance activities, fault reports, and equipment status for the user's region.

## How to Use
```
User: Generate operations report for May 2026
```

## Instructions for AI
1. Collect: month, year, report_format (optional)
2. Query maintenance_logs for user's region
3. Query fault_reports for user's region
4. Aggregate statistics:
   - Total maintenance activities
   - By type (preventive/corrective/emergency)
   - By status (completed/pending)
   - Fault occurrences by severity
   - Equipment status summary
5. Format as requested: markdown_table (default) or PDF

## Query Parameters
- month (required): 1-12
- year (required): 2020-2030
- report_format (optional): markdown_table | pdf

## Data Aggregation
```sql
SELECT 
  COUNT(*) as total_activities,
  COUNT(CASE WHEN maintenance_type = 'preventive' THEN 1 END) as preventive,
  COUNT(CASE WHEN maintenance_type = 'corrective' THEN 1 END) as adaptive,
  COUNT(CASE WHEN maintenance_type = 'emergency' THEN 1 END) as emergency,
  COUNT(CASE WHEN status = 'completed' THEN 1 END) as completed
FROM maintenance_logs
WHERE region_code = $1
AND EXTRACT(MONTH FROM created_at) = $2
AND EXTRACT(YEAR FROM created_at) = $3
```

## Output Format
```markdown
# Operations Report - May 2026
Region: REGION_A (Eastern Zone)

## Maintenance Summary
| Type | Count |
|------|-------|
| Preventive | 45 |
| Corrective | 12 |
| Emergency | 3 |

## Completion Rate: 94.4%

## Fault Reports
- Total: 8
- High severity: 2
- Critical severity: 0

## Equipment Status
| Status | Count |
|--------|-------|
| Operational | 156 |
| Standby | 12 |
| Under Maintenance | 8 |
```
