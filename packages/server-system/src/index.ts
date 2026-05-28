import si from 'systeminformation';

const REQUIRED_APPS = ['qgis', 'autocad', 'sketchup', 'revit', 'ETAP', 'SKM PowerTools'];

interface InstalledApp {
  name: string;
  version: string;
  path: string;
  required: boolean;
}

async function getInstalledSoftware(): Promise<InstalledApp[]> {
  const apps: InstalledApp[] = [];
  
  try {
    const processes = await si.processes();
    const runningApps = processes.list.map(p => p.name.toLowerCase());
    
    // Check for common engineering software
    const engineeringApps: { [key: string]: string } = {
      'qgis': 'QGIS',
      'qgis-bin': 'QGIS',
      'autocad': 'AutoCAD',
      'acad': 'AutoCAD',
      'sketchup': 'SketchUp',
      'revit': 'Revit',
      'etap': 'ETAP',
      'skm': 'SKM PowerTools'
    };
    
    for (const [process, displayName] of Object.entries(engineeringApps)) {
      const found = runningApps.some(app => app.includes(process));
      apps.push({
        name: displayName,
        version: 'detected',
        path: found ? 'Running' : 'Not running',
        required: REQUIRED_APPS.some(r => displayName.toLowerCase().includes(r))
      });
    }
  } catch (error) {
    console.error('Error detecting software:', error);
  }
  
  return apps;
}

async function main() {
  console.log('System Info MCP Server starting...');
  
  const installedApps = await getInstalledSoftware();
  console.log('Detected apps:', installedApps);
  
  const missingRequired = installedApps.filter(a => a.required && a.path === 'Not running');
  if (missingRequired.length > 0) {
    console.log('Missing required apps:', missingRequired.map(a => a.name));
  }
  
  console.log('System Info MCP Server ready');
}

main();
