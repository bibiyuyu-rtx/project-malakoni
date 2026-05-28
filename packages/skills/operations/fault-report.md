# Skill: Submit Fault Report

## Description
Reports electrical faults for equipment or infrastructure. ENGINEER reports require MANAGER approval before work can proceed.

## How to Use
```
User: Submit fault report - type: transformer_overheating, location: TRANS-001, severity: HIGH, description: "Abnormal heating detected at 85°C"
```

## Instructions for AI
1. Collect: fault_type, location_id, severity, description
2. Validate severity levels: LOW, MEDIUM, HIGH, CRITICAL
3. Check user role:
   - ENGINEER → Status "pending_approval" → Notify MANAGER
   - MANAGER/SUPER → Status "approved" → Work can proceed
4. For CRITICAL severity: Immediately notify all MANAGERs via WhatsApp
5. Record in fault_reports table
6. Return report ID for tracking

## Required Fields
- fault_type (required): Description of fault type
- location_id (required): Equipment or location ID
- severity (required): LOW | MEDIUM | HIGH | CRITICAL
- description (required): Detailed fault description
- reported_by (auto): Current user
- unit_code (auto): User's region
- status (auto): pending_approval or approved

## Severity Notifications
| Severity | Notification |
|----------|--------------|
| LOW | Log only |
| MEDIUM | Notification to assigned MANAGER |
| HIGH | WhatsApp to MANAGER immediately |
| CRITICAL | WhatsApp to all MANAGERs + SUPER immediately |

## Approval Workflow
```
ENGINEER submits → Status: pending_approval
MANAGER receives notification → Reviews → Approves/Rejects
If approved → Status: approved → Work can proceed
If rejected → Status: rejected → Notify ENGINEER with reason
```
