# Glow Diet

Glow Diet is a Flutter client for the Express API in the sibling `backend` folder. The API stores account and activity data in SQLite.

## Requirements

- Flutter with Dart 3.13.4 or newer within the version constraint in `pubspec.yaml`
- Node.js 22.13 or newer

## Run the API

From the project root, open a PowerShell terminal:

```powershell
npm start
```

The root `npm start` command starts the existing backend. On a fresh checkout, create `backend\.env` from `backend\.env.example` and install the backend dependencies first:

```powershell
Copy-Item .\backend\.env.example .\backend\.env
npm --prefix backend install
```

You can also run the backend directly with `Set-Location .\backend` followed by `npm start`.

The API listens on port 3000 by default and creates its SQLite database on startup. Keep the development `JWT_SECRET` in `.env` local; set a unique secret and production configuration before deployment.

## Run the Flutter app

In a second terminal:

```powershell
Set-Location .\frontend
flutter pub get
flutter run
```

The default API URL targets the Android emulator (`10.0.2.2`) or local web/iOS development (`localhost`). For a physical device or another API host, pass an API URL reachable from that device:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/api
```

Use HTTPS for deployed environments. The Android cleartext HTTP allowance is debug-only.

## Verify

```powershell
Set-Location .\backend
npm test
Set-Location ..\frontend
flutter analyze
flutter test
```

## Demo integrations

The scanner displays sample catalog items and does not analyze or upload photos. Coach responses use local rules. Password reset email and payment processing are not connected; subscription checkout is explicitly a demo and does not take payment.
