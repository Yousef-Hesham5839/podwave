# PodWave 🎧

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart)
![Riverpod](https://img.shields.io/badge/Riverpod-2.0-00BFA5?style=for-the-badge)
![Audio](https://img.shields.io/badge/just__audio-audio__service-7C4DFF?style=for-the-badge)

A modern, dark-themed **Podcast Player** built with **Flutter**, **Riverpod**, **`just_audio`**, and **`audio_service`**, supporting background audio execution, lock-screen media controls, live RSS feed parsing, and offline episode downloads.


---

## ✨ Key Features

- 🎧 **Background Audio Playback** — Continues playing seamlessly when the app is minimized or the screen is locked
- 🔒 **Lock Screen & Notification Controls** — Play, pause, seek, rewind 10s, and forward 30s directly from OS media controls
- 📡 **Live RSS Feed Parser** — Fetches and parses real podcast shows & episodes from XML/RSS feeds
- 📥 **Offline Downloads** — Download episodes locally with real-time progress indicator and play without internet
- 🎚️ **Full-Screen Player & Persistent Mini-Player** — Seekbar, playback speed (`1.0x` – `2.0x`), and bottom mini-player across screens
- 🌙 **Dark-First UI** — Custom dark slate & electric violet theme (`#0B0F19`, `#7C4DFF`, `#00E5FF`)

---

## 🏗️ Architecture

```text
lib/
├── core/
│   ├── audio/
│   │   └── audio_handler.dart       # BaseAudioHandler + just_audio bridge
│   └── theme/
│       └── app_theme.dart           # Dark Material 3 theme
├── features/
│   ├── podcasts/                    # RSS data source, entities, home & detail screens
│   ├── player/                      # Playback providers, full player & mini-player
│   └── downloads/                   # Offline download manager & local playback
└── main.dart
```

---

## 🚀 Getting Started

```bash
git clone https://github.com/Yousef-Hesham5839/podwave.git
cd podwave
flutter pub get
flutter run
```

---

## 📱 Screenshots

| Home | Latest Episodes | Now Playing | Featured Shows | Background Notification |
| :---: | :---: | :---: | :---: | :---: |
| <img src="screenshots/1.jpg" width="180"/> | <img src="screenshots/2.jpg" width="180"/> | <img src="screenshots/3.jpg" width="180"/> | <img src="screenshots/4.jpg" width="180"/> | <img src="screenshots/5.jpg" width="180"/> |


## 👤 Author

**Yousef Hesham**  
GitHub: [@Yousef-Hesham5839](https://github.com/Yousef-Hesham5839)