# SimplISS frontend (Flutter)

## API & Socket URLs

Defaults point at the **hosted** backend (Render):

- **API:** `https://simpleiss-backend.onrender.com/api/v1`
- **Socket:** `https://simpleiss-backend.onrender.com`

Configured in `lib/core/constants/api_endpoints.dart`.

### Phone on USB + hosted API (normal case)

**Do not pass `dart-define`.** The defaults above are already your live backend.

```bash
cd frontend
flutter run -d <device-id>
```

### Optional: backend running only on your PC

`localhost` works for **Flutter web on the same PC** or **Android emulator** (`10.0.2.2` instead of `localhost`).  
On a **real phone**, `localhost` means the phone itself — use your PC’s **LAN IP** (e.g. `http://192.168.1.x:3000`) or `adb reverse`, not `localhost`.

```bash
flutter run -d <device-id> --dart-define=API_URL=http://YOUR_PC_LAN_IP:3000/api/v1 --dart-define=SOCKET_URL=http://YOUR_PC_LAN_IP:3000
```

Or VS Code → **frontend (local backend :3000)** (see `.vscode/launch.json`) — still best for **emulator/web**; adjust IP for a physical device.

---

## Getting Started

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
