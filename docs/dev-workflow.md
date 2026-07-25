# Vasool OS – One-Click Development Guide

> **Zero-terminal workflow.** Press **F5** and everything starts automatically.

---

## Quick Start

1. Open the root workspace folder in VS Code:
   ```
   code "/Users/technotackle/Documents/New project"
   ```
2. Press **F5** (or go to **Run → Start Debugging**)
3. Choose a configuration from the dropdown:

| Configuration | Target |
|---|---|
| 🚀 Vasool OS – Android Device (Full Stack) | Your physical A024 phone |
| 🖥️ Vasool OS – macOS Desktop (Full Stack) | macOS native app |
| 📱 Vasool OS – iOS Simulator (Full Stack) | iPhone simulator |
| 📱 Vasool OS – Android Emulator (Full Stack) | Android emulator |

---

## What Happens When You Press F5

```
F5 pressed
  │
  ▼
preLaunchTask: "vasool: Start Backend"
  ├── Validates backend/.venv exists
  ├── Kills any process on port 8000
  ├── Activates virtual environment
  └── Starts: uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
  │
  ▼
preLaunchTask: "vasool: Wait for Backend"
  ├── Polls GET http://localhost:8000/health/live every 1s
  ├── Waits up to 60 seconds
  └── Signals "ready" when HTTP 200 is received
  │
  ▼
Flutter Debugger launches
  ├── Injects --dart-define=API_BASE_URL=http://<ip>:8000
  ├── Injects --dart-define=APP_ENV=development
  └── Attaches Dart VM debugger
  │
  ▼
[You debug normally with breakpoints, hot reload, etc.]
  │
  ▼
F5 Stop / Debug → Stop
  │
  ▼
postDebugTask: "vasool: Stop Backend"
  └── Sends SIGTERM → SIGKILL to backend process
```

---

## API_BASE_URL — How It's Configured

| Target | API_BASE_URL | Why |
|---|---|---|
| Android Physical Device | `http://192.168.0.6:8000` | Physical phone can't use `localhost` — uses Mac's LAN IP |
| Android Emulator | `http://10.0.2.2:8000` | AVD maps `10.0.2.2` to the host machine |
| iOS Simulator | `http://localhost:8000` | Simulator shares the Mac's network stack |
| macOS Desktop | `http://localhost:8000` | Same machine |

> **LAN IP Note:** The Android Device config uses `192.168.0.6` (detected automatically
> from `ipconfig getifaddr en0`). If your IP changes, VS Code will re-detect it on next launch.

The Flutter app reads the URL at startup via:
```dart
// lib/core/config/app_config.dart
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
```

---

## Changing Environments

### Switch to QA/Staging
Select **"Flutter – QA (Android Device)"** from the F5 dropdown — this points to
`https://api-qa.vasool.app` and does not start a local backend.

### Change Backend Port
Edit `.vscode/tasks.json` and `.vscode/launch.json` — change `8000` to your desired port.
Or set the `BACKEND_PORT` environment variable in `tasks.json`.

### Change LAN IP (if your IP changes)
The tasks auto-detect it with `ipconfig getifaddr en0`, but the `launch.json` Flutter configs
have it hardcoded. Update the `--dart-define=API_BASE_URL=http://<YOUR_IP>:8000` lines in
`.vscode/launch.json`.

---

## Running Individual Tasks (Without F5)

Open the Command Palette (`⌘⇧P`) → **Tasks: Run Task**:

| Task | What it does |
|---|---|
| `vasool: Start Backend` | Starts uvicorn with auto-reload |
| `vasool: Wait for Backend` | Health-poll until ready |
| `vasool: Stop Backend` | Kills backend process on port 8000 |
| `vasool: Flutter – Android Device (dev)` | Runs flutter without VS Code debugger |

---

## Error Reference

| Error | Cause | Fix |
|---|---|---|
| `❌ Virtual environment not found` | `.venv` missing in `backend/` | `cd backend && python -m venv .venv && .venv/bin/pip install -e ".[dev]"` |
| `⚠️ Port 8000 already in use` | Previous backend still running | Auto-killed. Or run task `vasool: Stop Backend` |
| `❌ Backend did not start within 60s` | uvicorn crashed on startup | Check `.vscode/task – vasool: Start Backend` terminal tab for traceback |
| `NoInternetException` on physical device | Wrong LAN IP | Verify your IP: `ipconfig getifaddr en0` and update `launch.json` |

---

## Files Created

```
.vscode/
├── launch.json      ← F5 debug configurations (Flutter + Backend Only)
├── tasks.json       ← Backend start/stop/wait tasks
├── settings.json    ← Python venv, Dart, formatter settings
└── extensions.json  ← Recommended VS Code extensions
```

---

## Backend Only Debugging (FastAPI Breakpoints)

Select **"Backend Only"** from F5 dropdown to launch FastAPI with the Python debugger.
This lets you set breakpoints in Python code. The Flutter app must connect to this
separately using `flutter run --dart-define=API_BASE_URL=http://localhost:8000`.
