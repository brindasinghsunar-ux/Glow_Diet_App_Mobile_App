# Glow Diet

The repository contains an Express/SQLite API in `backend` and the Flutter app in `frontend`.

## Run locally

Start the API from the repository root. If it is already running, this command reports that and leaves it running:

```powershell
npm start
```

In a second PowerShell terminal, start Flutter from the repository root with:

```powershell
npm run app
```

This runs `flutter pub get` and launches the app in Chrome from `frontend`. For Android, start an emulator and run `flutter run` from `frontend` instead.

The API listens on port 3000 and initializes the SQLite database on startup. See [frontend/README.md](frontend/README.md) for API configuration, device networking, and demo integration details.

## Run from VS Code on the Pixel emulator

Install the Flutter and Dart VS Code extensions, then open the repository root in VS Code. Start the API in a terminal with `npm start`. Select **Pixel_6a** from the Flutter device selector, choose **Glow Diet (Android emulator)** in Run and Debug, and press **F5**. The launch configuration runs the Flutter app from `frontend` and connects to the API through the Android emulator host address (`10.0.2.2`).

## Tests

Run backend tests from the repository root:

```powershell
npm test
```

Run Flutter checks from `frontend`:

```powershell
Set-Location .\frontend
flutter analyze
flutter test
```
