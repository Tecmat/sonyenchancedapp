# Sony Enhanced App

An unofficial, modern remote-control app for the **Sony Alpha A7 III** (and other PlayMemories-era Alpha bodies), built with **Flutter**.

## Features (v0.1.0)

- Wi-Fi remote connection via the Sony Camera Remote API (HTTP/JSON on `192.168.122.1:8080`)
- Live View (MJPEG stream) with real-time preview
- Remote shutter (`actTakePicture`)
- Shoot mode switching (Still / Movie)
- Camera event polling (`getEvent`)
- Dark, modern UI — single codebase for **Android (APK)** and **Linux desktop (AppImage)**

## How to use

1. On the camera: **MENU → Network → PC Remote Function → On**, and connect to its Wi-Fi (SSID `DIRECT-xxxx`).
2. On your device/PC: join the same `DIRECT-xxxx` network.
3. Launch the app, keep the default IP `192.168.122.1`, tap **Connect to Camera**.

## Build

```bash
# Android APK
flutter build apk --release

# Linux desktop / AppImage
flutter build linux --release
```

## Architecture

```
lib/
├── main.dart                  # entry point
├── models/                    # CameraInfo, CameraEvent
├── services/
│   ├── sony_camera_api.dart   # HTTP/JSON client for Sony Camera Remote API
│   └── liveview_service.dart  # MJPEG stream parser
├── providers/
│   └── camera_provider.dart   # state management (ChangeNotifier)
├── screens/
│   ├── connect_screen.dart    # connection UI
│   └── liveview_screen.dart   # liveview + shutter UI
└── theme/app_theme.dart       # dark theme
```
