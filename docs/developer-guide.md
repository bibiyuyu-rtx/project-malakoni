# Developer Guide

## Project Structure
```
project-malakoni/
├── packages/
│   ├── gateway/           # Express API + WebSocket server
│   │   ├── src/
│   │   │   ├── index.ts           # Entry point
│   │   │   ├── routes/            # API routes
│   │   │   ├── middleware/        # Auth, RBAC, error handling
│   │   │   ├── db/               # Database connection
│   │   │   └── utils/            # Logger
│   │   └── Dockerfile
│   │
│   ├── server-data/       # PostgreSQL MCP Server
│   │   └── src/index.ts
│   │
│   ├── server-whatsapp/   # WhatsApp Cloud API
│   │   └── src/index.ts
│   │
│   ├── server-system/      # Local system detection
│   │   └── src/index.ts
│   │
│   └── skills/            # Task definitions (markdown)
│       ├── electrical/
│       └── operations/
│
├── infrastructure/
│   ├── postgres/          # DB migrations
│   └── nginx/             # Reverse proxy config
│
└── local-connectors/      # User-side MCP servers
    └── system-info/
```

## Development Setup

###  Prerequisites
- Node.js 20+
- Docker Desktop
- PostgreSQL 15 + PostGIS

### Install Dependencies
```bash
cd packages/gateway && npm install
cd packages/server-data && npm install
cd packages/server-whatsapp && npm install
```

### Run Locally
```bash
# Terminal 1: Gateway
cd packages/gateway && npm run dev

# Terminal 2: Data Server
cd packages/server-data && npm run dev

# Terminal 3: WhatsApp Server
cd packages/server-whatsapp && npm run dev
```

## Adding New Skills

### Step 1: Create Skill Definition
Create `packages/skills/operations/new-task.md`:
```markdown
# Skill: New Task Name
...
```

### Step 2: Implement Logic
Add route handler in gateway service:
```typescript
// packages/gateway/src/routes/newtask.ts
router.post('/new-task', authMiddleware, async (req, res) => {
  // Implementation
});
```

### Step 3: Add Route
Import in index.ts:
```typescript
import { newtaskRouter } from './routes/newtask';
app.use('/api/new-task', newtaskRouter);
```

### Step 4: Document
Update user-guide.md

## API Reference

### Authentication
```
POST /api/auth/login
Body: { username, password }
Response: { token, user }
```

### Assets
```
GET /api/assets
GET /api/assets/:id
Authorization: Bearer <token>
```

### Approvals
```
GET /api/approvals
POST /api/approvals/:id/approve
POST /api/approvals/:id/reject
Authorization: Bearer <token> (MANAGER/SUPER only)
```

## Testing
```bash
cd packages/gateway && npm test
```

## Docker Commands
```bash
# Build all images
docker-compose build

# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```
