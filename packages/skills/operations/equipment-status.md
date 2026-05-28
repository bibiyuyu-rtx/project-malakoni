# Skill: Update Equipment Status

## Description
Updates the status of electrical equipment after repair or maintenanceCompletion. ENGINEER changes require MANAGER approval.

## How to Use
```
User: Update equipment TRANS-001 status to operational, remarks: "Transformer coils replaced, passing all tests"
```

## Instructions for AI
1. Collect: equipment_id, new_status, remarks
2. Validate:
   - Equipment exists
   - New status is valid enum
   - User has region access
3. Check user role:
   - ENGINEER → Create pending change in approval_queue
   - MANAGER/SUPER → Update directly
4. If ENGINEER:
   - Store old status for rollback
   - Create approval request
   - Notify MANAGER
5. After approval: Update status, log history

## Required Fields
- equipment_id (required): Valid equipment ID
- new_status (required): operational | standby | under_maintenance | decommissioned
- remarks (required): Reason for status change

## Status Enum Values
- operational: Equipment functioning normally
- standby: Available but not in use
- under_maintenance: Currently being worked on
- decommissioned: No longer in service

## Change History
All status changes are logged with:
- old_status
- new_status
- changed_by
- changed_at
- remarks

## Approval Flow
```
ENGINEER requests change
→ Creates approval_queue entry
→ MANAGER receives WhatsApp notification
→ MANAGER reviews: equipment history, requested change, remarks
→ APPROVE: Status updated, ENGINEER notified
→ REJECT: No change, ENGINEER notified with reason
```
