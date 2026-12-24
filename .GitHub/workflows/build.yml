name: Build APK

on:
  workflow_dispatch:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: subosito/flutter-action@v2
        with:
          channel: stable

      - name: Create project skeleton
        run: |
          mkdir -p /tmp/app_tmp
          flutter create --org com.example --project-name hub /tmp/app_tmp
          mkdir -p lib
          for f in main.dart login_screen.dart tournament_list_screen.dart; do
            if [ -f "$f" ]; then mv "$f" lib/; fi
          done
          cp -rn /tmp/app_tmp/. .

      - name: Add packages
        run: |
          flutter pub add firebase_core firebase_auth cloud_firestore google_sign_in

      - name: Build APK
        run: flutter build apk --release

      - uses: actions/upload-artifact@v4
        with:
          name: hub-apk
          path: build/app/outputs/flutter-apk/app-release.apk
