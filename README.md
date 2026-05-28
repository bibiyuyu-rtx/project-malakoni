# project-malakoni
Open source MCP platform for electrical engineering operations - Democratizing expertise through AI

## What is This?
project-malakoni enables any electrical engineering employee (operators, technicians, managers) to execute standard company tasks through AI-powered conversations. Built on MCP (Model Context Protocol), it bridges AI assistants like Goose with your company's data and workflow systems.

## Features
- **Role-Based Access Control**: SUPER, MANAGER, ENGINEER roles with appropriate permissions
- **Region-Based Data Filtering**: 10 regions (A-J) with dedicated data isolation
- **WhatsApp Notifications**: Real-time alerts for approvals and updates
- **Local System Integration**: Detects installed software on user machines
- **Electrical Engineering Skills**: Pre-built tasks for common operations
- **Feasibility Reports**: PDF generation with technical and economic calculations

## Architecture
```
Users (Windows/Mac/Linux)
    └── Goose Desktop + Local MCP Servers
           └── Cloud Gateway (Your VPS)
                  ├── PostgreSQL + PostGIS
                  ├── WhatsApp Cloud API
                  └── Skills/LLM Processing
```

## Quick Start
```bash
# Clone the repository
git clone https://github.com/bibiyuyu-rtx/project-malakoni.git
cd project-malakoni

# Copy environment template
cp .env.example .env

# Start services
docker-compose up -d
```

## Tech Stack
- **Language**: TypeScript/Node.js
- **Database**: PostgreSQL 15 + PostGIS
- **MCP Servers**: Custom TypeScript servers
- **Gateway**: Express.js + WebSocket
- **Notifications**: WhatsApp Cloud API
- **Deployment**: Docker + Dokploy

## Project Structure
```
├── packages/
│   ├── gateway/          # Central auth & API service
│   ├── server-data/      # PostgreSQL MCP server
│   ├── server-whatsapp/  # WhatsApp notification server
│   ├── server-system/    # Local system info server
│   └── skills/           # Task definitions (markdown)
├── infrastructure/
│   ├── postgres/         # DB migrations & schemas
│   └── nginx/            # Reverse proxy config
├── local-connectors/     # User-side MCP server templates
└── docs/                 # Documentation
```

## Roles & Permissions
| Role | Read | Write | Approve | Admin |
|------|------|-------|---------|-------|
| ENGINEER | ✅ | ❌ (needs approval) | ❌ | ❌ |
| MANAGER | ✅ | ✅ | ✅ | ❌ |
| SUPER | ✅ | ✅ | ✅ | ✅ |

## License
MIT License - See LICENSE file
