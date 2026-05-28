# Local Connectors - System Info MCP Server

## Overview
This MCP server runs on the USER's local machine to provide information about installed software and system capabilities. This helps determine if users have the required tools for specific tasks.

## Prerequisites
- Node.js 18+
- Windows, Mac, or Linux

## Installation

### Step 1: Clone the repository
```powershell
git clone https://github.com/bibiyuyu-rtx/project-malakoni.git
cd project-malakoni/local-connectors/system-info
npm install
```

### Step 2: Configure Goose Desktop
Add to your Goose settings file (`C:\Users\PLN\AppData\Roaming\Goose\settings.json`):

```json
{
  "mcpServers": {
    "system-info": {
      "command": "node",
      "args": ["dist/index.js"],
      "cwd": "C:\\path\\to\\project-malakoni\\local-connectors\\system-info"
    }
  }
}
```

### Step 3: Restart Goose Desktop

## What It Detects

### Engineering Software
| Software | Required For |
|----------|--------------|
| QGIS | Spatial data analysis |
| AutoCAD | Electrical drawings |
| SketchUp | 3D modeling |
| Revit | BIM projects |
| ETAP | Power system analysis |
| SKM PowerTools | Arc flash analysis |

### System Capabilities
- Available RAM
- Disk space
- Network connectivity
- OS version

## Usage

### In Goose Chat
```
User: What software do I have installed for electrical engineering?

AI (via system-info MCP):
- QGIS ✓ Installed
- AutoCAD ✗ Not found
- ETAP ✗ Not found

Recommendation: Install AutoCAD and ETAP for full functionality.
```

## Security Notes
- This runs locally on user's machine only
- No sensitive data is transmitted
- Only installed software list is exposed
