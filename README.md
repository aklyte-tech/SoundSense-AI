# SoundSense 2.0 — Final Project

SoundSense is the existing Flutter + Django AI-powered sound analysis application, upgraded in six phases. This delivery keeps the original project structure and features and includes the Phase 1–5 improvements.

## Project structure

```text
SoundSense/
├── frontend/
│   └── soundsenseflutter/       # Flutter Android/mobile application
├── backend/
│   └── finalproject/
│       └── soundpro/            # Django backend
│           ├── soundsense/      # App, APIs, templates, AI services
│           ├── media/           # Existing sample/user audio media
│           ├── db.sqlite3       # Existing SQLite database
│           ├── manage.py
│           ├── requirements.txt
│           └── .env.example
├── README.md
└── PHASE_6_FINAL_RELEASE.md
```

## Existing and upgraded features

- Registration and login screens
- Sound analysis using the existing YAMNet/TensorFlow pipeline
- Sound history
- Live sound monitoring page (device and permission support required)
- Voice recording and analysis
- Speech-to-text and text-to-speech tools
- Announcement recording, transcription and summaries
- User profile and existing administration pages
- Refreshed Flutter welcome screen and shared visual theme
- Centralized Flutter API base URL configuration
- Backend health endpoint (`/api/health/`)
- AI sound insights with confidence interpretation and cautious possible-event prompts
- Sound analytics API and downloadable PDF report

## 1. Backend setup (Windows)

Open PowerShell in `SoundSense\backend\finalproject\soundpro`:

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install --upgrade pip setuptools wheel
pip install -r requirements.txt

# Development-only settings for this terminal session
$env:DJANGO_SECRET_KEY = 'replace-with-a-long-random-secret-for-local-development'
$env:DJANGO_DEBUG = '1'
$env:DJANGO_ALLOWED_HOSTS = '127.0.0.1,localhost,10.0.2.2'

python manage.py check
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

Check the backend at `http://127.0.0.1:8000/api/health/`.

For first-time setup, use the included `.env.example` as a reference. Do not commit real API keys or production secrets. TensorFlow, TensorFlow Hub, SpeechBrain, PyAV and audio-device packages may require a compatible Python version and platform-specific system dependencies. If installation fails, record `python --version` and the complete pip error before changing package versions.

## 2. Flutter setup

Open a second terminal in `SoundSense\frontend\soundsenseflutter`:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter run
```

The default API URL is `http://10.0.2.2:8000`, suitable for the standard Android emulator.

For a physical Android phone and computer on the same Wi-Fi network, find the computer's LAN IPv4 address and run:

```powershell
flutter run --dart-define=SOUNDSENSE_API_URL=http://YOUR_PC_IP:8000
```

Replace `YOUR_PC_IP` with the computer's actual LAN IP. Keep the Django server running with `runserver 0.0.0.0:8000`.

## 3. Analytics and PDF endpoints

- `GET /analytics-api/?email=YOUR_REGISTERED_EMAIL`
- `GET /analytics-report.pdf?email=YOUR_REGISTERED_EMAIL`

These endpoints follow the existing email-based account convention in this project. They are not a substitute for authenticated, authorization-checked production APIs. Do not deploy publicly with personal data until proper API authentication and per-user authorization have been implemented and tested.

## 4. Important backup instructions

Before replacing an existing installation, make a separate backup of:

- `backend/finalproject/soundpro/db.sqlite3`
- `backend/finalproject/soundpro/media/`
- Any local `.env` file and API credentials (store securely; do not share them)

This ZIP contains the project's existing SQLite database and media assets. Run migrations on a backup first if this is an existing live installation.

## 5. Validation status

The source package was checked for ZIP integrity and Python files were syntax-compiled during packaging. The full Django dependency stack, TensorFlow/YAMNet inference, Flutter analyzer, Android build and physical-device workflows must still be tested on the developer's machine. No claim of a completed end-to-end device test is made.

Sound classifications and possible alarm/siren/glass-break prompts are probabilistic model outputs. SoundSense is not a certified emergency-warning, medical, security or life-safety system. Never rely on it instead of certified alarms or emergency services.




backend:
cd backend\finalproject\soundpro
venv\Scripts\activate
python manage.py runserver


frontend:
cd frontend\soundsenseflutter

flutter run -d web-server --web-port 5000
