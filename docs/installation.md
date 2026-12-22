# Installation (Windows 11)

## 1. Backend + models (artifacts are already included)
```bat
python -m venv .venv && .venv\Scripts\activate
pip install -r backend\requirements.txt
cd backend && python -m pytest tests -q
cd .. && run_backend.bat
```
Open http://localhost:8000/docs. The pickled models need **scikit-learn 1.9.1** (pinned). If you use another version, re-train: `run_pipeline.bat`.

## 2. Mobile app on a physical phone
1. Phone: enable Developer options + USB debugging, connect by USB.
2. `cd mobile`, run `setup_android.ps1` (runs `flutter create` for the android/ folder, adds INTERNET permission and cleartext HTTP for the LAN API, `flutter pub get`).
3. `flutter analyze` then `flutter test` then `flutter run`.
4. `localhost` on the phone is the phone itself. Use the PC's LAN IP (`ipconfig` → IPv4), e.g. `http://192.168.1.20:8000`, set in **Settings → API address**, press **Test**. Same Wi-Fi network required; allow inbound TCP 8000 in Windows Firewall.
   (Alternative without Wi-Fi: `adb reverse tcp:8000 tcp:8000` and use `http://localhost:8000`.)
5. Release APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.

## 3. Re-train
`run_pipeline.bat` (≈2 min). Outputs: `machine-learning/models`, `reports`, `visualizations`.
