const fs = require('fs');
const path = require('path');
const { spawn, spawnSync } = require('child_process');

const rootDir = __dirname;
const appDir = path.join(rootDir, 'gearshare_app');
const backendDir = path.join(appDir, 'backend');
const frontendDir = path.join(appDir, 'frontend');
const isWin = process.platform === 'win32';
const checkOnly = process.argv.includes('--check');

function log(tag, msg) {
  console.log(`[${tag}] ${msg}`);
}

function validateStructure() {
  const required = [
    path.join(backendDir, 'server.js'),
    path.join(backendDir, 'package.json'),
    path.join(frontendDir, 'pubspec.yaml'),
    path.join(frontendDir, 'lib', 'main.dart'),
  ];
  for (const item of required) {
    if (!fs.existsSync(item)) {
      log('ERROR', `Missing required file: ${item}`);
      process.exit(1);
    }
  }

  for (let i = 1; i <= 7; i++) {
    const exp = path.join(rootDir, `EXP ${i}`);
    if (
      !fs.existsSync(path.join(exp, 'frontend')) ||
      !fs.existsSync(path.join(exp, 'backend')) ||
      !fs.existsSync(path.join(exp, 'images'))
    ) {
      log('WARN', `EXP ${i} is missing one of frontend/, backend/, or images/.`);
    }
  }
}

function ensureBackendDeps() {
  const nm = path.join(backendDir, 'node_modules');
  if (fs.existsSync(nm)) return true;

  log('BACKEND', 'Installing backend dependencies (npm install)...');
  const res = spawnSync(isWin ? 'npm.cmd' : 'npm', ['install'], {
    cwd: backendDir,
    stdio: 'inherit',
    shell: isWin,
  });
  return res.status === 0;
}

function ensureFrontendDeps() {
  const dartTool = path.join(frontendDir, '.dart_tool');
  if (fs.existsSync(dartTool)) return true;

  log('FRONTEND', 'Resolving Flutter dependencies (flutter pub get)...');
  let res = spawnSync(isWin ? 'flutter.bat' : 'flutter', ['pub', 'get', '--offline'], {
    cwd: frontendDir,
    stdio: 'inherit',
    shell: isWin,
  });
  if (res.status !== 0) {
    res = spawnSync(isWin ? 'flutter.bat' : 'flutter', ['pub', 'get'], {
      cwd: frontendDir,
      stdio: 'inherit',
      shell: isWin,
    });
  }
  return res.status === 0;
}

validateStructure();

const envPath = path.join(backendDir, '.env');
const hasEnv = fs.existsSync(envPath);

if (checkOnly) {
  log('CHECK', 'Integrated GearShare app structure OK.');
  log('CHECK', `Backend dir: ${backendDir}`);
  log('CHECK', `Frontend dir: ${frontendDir}`);
  log('CHECK', `Backend .env present: ${hasEnv}`);
  if (!hasEnv) {
    log(
      'CHECK',
      'Note: Copy gearshare_app/backend/.env.example to .env and add MONGODB_URI to enable live MongoDB Atlas CRUD.'
    );
  }
  process.exit(0);
}

const children = [];
function shutdown() {
  log('GEARSHARE', 'Shutting down backend and frontend...');
  for (const child of children) {
    if (!child || child.killed) continue;
    try {
      if (isWin) {
        spawnSync('taskkill', ['/pid', String(child.pid), '/f', '/t'], {
          stdio: 'ignore',
        });
      } else {
        child.kill('SIGTERM');
      }
    } catch (_) {}
  }
  process.exit(0);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

log('GEARSHARE', 'Starting Complete GearShare Application (EXP 1 - EXP 7 Integrated)...');

// 1. Start Backend if .env is configured
if (hasEnv) {
  if (ensureBackendDeps()) {
    log('BACKEND', 'Starting Node.js/Express server on http://localhost:5000 ...');
    const backend = spawn(process.execPath, ['server.js'], {
      cwd: backendDir,
      stdio: 'inherit',
    });
    backend.on('exit', (code) => {
      if (code !== 0 && code !== null) {
        log('BACKEND', `Backend exited with code ${code}. Frontend will use offline fallback data.`);
      }
    });
    children.push(backend);
  } else {
    log('WARN', 'Backend npm install failed. Continuing with frontend fallback mode.');
  }
} else {
  log(
    'BACKEND',
    'Skipped live MongoDB startup (gearshare_app/backend/.env not found). Copy .env.example to .env and add MONGODB_URI for live DB connectivity.'
  );
  log('BACKEND', 'Frontend will launch seamlessly using built-in fallback data.');
}

// 2. Start Flutter Frontend in Chrome
if (!ensureFrontendDeps()) {
  log('ERROR', 'Failed to resolve Flutter dependencies.');
  shutdown();
}

log('FRONTEND', 'Launching GearShare Flutter Web app in Google Chrome...');
const frontend = spawn(
  isWin ? 'flutter.bat' : 'flutter',
  ['run', '-d', 'chrome'],
  {
    cwd: frontendDir,
    stdio: 'inherit',
    shell: isWin,
  }
);

frontend.on('exit', (code) => {
  log('FRONTEND', `Flutter frontend exited (code ${code ?? 0}).`);
  shutdown();
});

children.push(frontend);
