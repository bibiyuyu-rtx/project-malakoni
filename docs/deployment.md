# Deployment Guide

## Prerequisites
- Dokploy account configured
- GitHub repository connected
- Domain: malakoni.satudata.xyz

## Deployment via Dokploy

### Step 1: Configure GitHub Integration
1. Login to Dokploy: https://dokploy.satudata.xyz
2. Go to Applications → Add Application
3. Select "docker-compose" type
4. Connect to GitHub: bibiyuyu-rtx/project-malakoni
5. Set branch: main

### Step 2: Environment Variables
Configure in Dokploy dashboard:
```
POSTGRES_DB=malakoni_db
POSTGRES_USER=malakoni_user
POSTGRES_PASSWORD=<secure-password>
JWT_SECRET=<32-char-secret>
WHATSAPP_PHONE_NUMBER_ID=<from-meta>
WHATSAPP_BUSINESS_ACCOUNT_ID=<from-meta>
WHATSAPP_ACCESS_TOKEN=<from-meta>
WHATSAPP_WEBHOOK_SECRET=<random-string>
GATEWAY_URL=https://malakoni.satudata.xyz
```

### Step 3: Database Setup
Dokploy provides managed PostgreSQL:
1. Create database: malakoni_db
2. Note connection string
3. Set DATABASE_URL environment variable

### Step 4: Run Migrations
```bash
# Connect to server
docker-compose exec postgres psql -U malakoni_user -d malakoni_db -f /docker-entrypoint-initdb.d/001_initial_schema.sql
```

### Step 5: WhatsApp Setup
1. Create Meta Business Account
2. Set up WhatsApp Business API
3. Get credentials from Meta Developer Console
4. Configure in Dokploy environment

## Local Development

### Quick Start
```bash
# Clone
git clone https://github.com/bibiyuyu-rtx/project-malakoni.git
cd project-malakoni

# Setup environment
cp .env.example .env
# Edit .env with your values

# Start services
docker-compose up -d

# Check status
docker-compose ps
```

### Access Services
| Service | URL |
|---------|-----|
| Gateway API | http://localhost:3000 |
| Health Check | http://localhost:3000/health |
| PostgreSQL | localhost:5432 |

## CI/CD Pipeline

### GitHub Actions
- On push to main: Automatic deployment
- On PR: Test & build only
- Manual deploy via GitHub UI

### Dokploy Webhooks
Configure webhook in GitHub:
1. Settings → Webhooks → Add
2. Payload URL: https://dokploy.satudata.xyz/api/webhooks/github
3. Events: push, release
