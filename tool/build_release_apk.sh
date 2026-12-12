#!/usr/bin/env bash
# Smaller release APKs: per-CPU split + production env (no fat x86 bundle).
set -euo pipefail
cd "$(dirname "$0")/.."
dart run tool/sync_firebase_env.dart 2>/dev/null || true
flutter pub get
flutter build apk --release \
  --split-per-abi \
  --target-platform android-arm64 \
  --dart-define-from-file=env.production.json
echo ""
ls -lh build/app/outputs/flutter-apk/app-*-release.apk
echo "Motorola / most phones (arm64): adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"