# Skill: Create Equipment Maintenance Log

## Description
Creates a standardized maintenance log entry for electrical equipment. All engineers can submit, but ENGINEER submissions require MANAGER approval.

## How to Use
```
User: Create maintenance log for equipment TRANS-001, type preventive, description: "Quarterly transformer inspection completed"
```

## Instructions for AI
1. Collect: equipment_id, maintenance_type, description
2. Validate: equipment_id exists in database
3. Check user role:
   - If ENGINEER: Create pending entry → Notify MANAGER
   - If MANAGER/SUPER: Create approved entry directly
4. Log to maintenance_logs table
5. Send WhatsApp notification to relevant MANAGER

## Required Fields
- equipment_id (required): Valid equipment ID
- maintenance_type (required): preventive | corrective | emergency
- description (required): Work description
- performed_by (auto): Current user
- unit_code (auto): User's region
- status (auto): pending_approval or approved

## Data Validation
- Validate equipment_id exists in electrical_assets
- maintenance_type must be valid enum
- description minimum 10 characters

## Approval Flow
- ENGINEER → Creates entry with status "pending_approval"
- MANAGER → Creates entry with status "approved"
- SUPER → Creates entry with status "approved"
- MANAGER receives WhatsApp notification for pending items
