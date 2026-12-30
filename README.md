# SoundSense-AI

**AI-Powered Sound Analysis and Intelligent Audio Assistant**

SoundSense-AI is an intelligent audio analysis platform built with Flutter and Django. It uses the YAMNet machine learning model to identify and classify sounds from uploaded audio files and provides useful insights through an interactive dashboard.

## Features

- **User Authentication** – User registration and login.
- **AI Sound Analysis** – Upload audio files and identify sounds using the YAMNet model.
- **Sound History** – View previously analysed audio files and their results.
- **Analytics Dashboard** – View sound analysis statistics and insights.
- **PDF Reports** – Generate and view sound analysis reports.
- **AI Voice & Text Assistant** – Convert voice to text and text to voice.
- **Announcements** – Record or upload audio, generate transcriptions, extract key information, and create summaries.
- **User Profile** – View and update account information.

## Technology Stack

### Frontend
- Flutter
- Dart
- Material Design

### Backend
- Python
- Django
- Django REST Framework
- REST APIs

### Machine Learning
- YAMNet
- TensorFlow
- Audio Classification

### Database
- SQLite / Configured Django Database

## Project Structure

```text
SoundSense-AI/
│
├── frontend/
│   └── soundsenseflutter/
│       ├── lib/
│       │   ├── config/
│       │   ├── pages/
│       │   ├── widgets/
│       │   └── main.dart
│       └── pubspec.yaml
│
├── backend/
│   └── finalproject/
│       └── soundpro/
│           ├── manage.py
│           ├── settings.py
│           ├── urls.py
│           └── application modules
│
└── README.md
```

## Installation and Setup

### 1. Clone the Repository

```bash
git clone https://github.com/ansarkp100/SoundSense-AI.git
cd SoundSense-AI
```

### 2. Set Up the Django Backend

Navigate to the backend project directory:

```bash
cd backend/finalproject/soundpro
```

Create a virtual environment:

```bash
python -m venv venv
```

Activate it on Windows:

```bash
venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

Apply database migrations:

```bash
python manage.py migrate
```

Start the Django server:

```bash
python manage.py runserver
```

Backend URL:

```text
http://127.0.0.1:8000/
```

### 3. Set Up the Flutter Frontend

Open another terminal and navigate to:

```bash
cd frontend/soundsenseflutter
```

Install Flutter dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

For Chrome:

```bash
flutter run -d chrome
```

## API Configuration

Configure the backend URL in:

```text
lib/config/api_config.dart
```

Example:

```dart
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'SOUNDSENSE_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  static Uri endpoint(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath');
  }
}
```

For Android Emulator, use:

```text
http://10.0.2.2:8000
```

## How It Works

1. Users register or log in to SoundSense-AI.
2. Users upload an audio file through the Flutter application.
3. The audio file is sent to the Django backend.
4. The backend processes the audio using the YAMNet model.
5. The model identifies possible sound categories and confidence scores.
6. Analysis results are returned to the Flutter application.
7. Users can view analysis history, analytics, and PDF reports.

## Machine Learning Model

SoundSense-AI uses **YAMNet**, a pretrained audio event classification model, to recognise different sound categories from audio input.

The model helps identify sound events and provides prediction results with confidence scores.

## Future Enhancements

- Real-time sound detection.
- Improved sound classification accuracy.
- More detailed audio analytics.
- Additional language support.
- Enhanced AI-powered audio insights.
- Improved mobile application experience.

## Developer

**K ANSAR**

- GitHub: https://github.com/ansarkp100
- Portfolio: https://ansarkp10.github.io/

---

**SoundSense-AI – Making Sound Intelligence Smarter.**
