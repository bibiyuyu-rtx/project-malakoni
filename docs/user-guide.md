# project-malakoni - User Guide

## Getting Started

### 1. Prerequisites
- Goose Desktop installed
- Account created by SUPER user
- WhatsApp number registered

### 2. Installation
No installation needed! Just open Goose Desktop and start chatting.

### 3. Your First Login
```
SUPER user will provide:
- Username
- Password
- Assigned region
```

### 4. Available Tasks

#### For ENGINEERs:
| Task | Description | Approval |
|------|-------------|----------|
| Create Maintenance Log | Record maintenance work | MANAGER approval |
| Submit Fault Report | Report equipment issues | MANAGER approval |
| Update Equipment Status | Change equipment status | MANAGER approval |
| View Operations Report | View monthly summary | No approval |
| Calculate Cable Size | Electrical calculations | No approval |
| Generate Feasibility Report | Project reports | No approval |

#### For MANAGERs:
| Task | Description | Approval |
|------|-------------|----------|
| All ENGINEER tasks | Execute without approval | No approval |
| Approve Requests | Review pending requests | No approval |
| Reject Requests | Decline with reason | No approval |

#### For SUPER:
| Task | Description |
|------|-------------|
| All MANAGER tasks | Full access |
| User Management | Create/edit users |
| View All Regions | Access any region |

### 5. Talking to the AI

#### Examples:
```
"Create maintenance log for TRANS-001, type preventive, description: oil change completed"

"Submit fault report for cable break near pole PL-123, severity HIGH"

"Calculate cable size for 100kW load, 380V voltage, 150m distance"

"Generate operations report for April 2026"

"Update equipment status for GEN-05 to standby, remarks: scheduled shutdown"
```

### 6. Approval Process (ENGINEER)

When you submit a task requiring approval:
1. Status shows "pending_approval"
2. MANAGER receives WhatsApp notification
3. Wait for MANAGER approval
4. Status updates to "approved" when approved
5. If rejected, you'll see the reason

### 7. Region-Based Access

You can only access:
- Data from your assigned region
- Assets within your region
- Your region's maintenance logs

SUPER can access all regions.

### 8. WhatsApp Notifications

You'll receive WhatsApp messages for:
- Pending approvals (MANAGER)
- Request approved/rejected (ENGINEER)
- Critical fault alerts (all)
- System announcements (all)

### 9. Troubleshooting

| Issue | Solution |
|-------|----------|
| "Access denied" | Contact SUPER - wrong role assigned |
| "Region not found" | Contact SUPER - region not assigned |
| No WhatsApp notification | Check phone number in profile |
| Task rejected | Check reason and resubmit |

## Support
Contact your SUPER user for account issues.
