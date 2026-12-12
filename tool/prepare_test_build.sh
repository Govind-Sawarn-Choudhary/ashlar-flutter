#!/usr/bin/env bash
# Firebase phone OTP + release APK for device testing (arm64, live VPS API).
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ ! -f android/app/google-services.json ]]; then
  echo "Missing android/app/google-services.json — see FIREBASE_SETUP.md"
  exit 1
fi

dart run tool/sync_firebase_env.dart
flutter pub get
flutter analyze lib/core/auth lib/features/user/presentation/auth lib/features/lawyer/presentation/auth

flutter build apk --release \
  --split-per-abi \
  --target-platform android-arm64 \
  --dart-define-from-file=env.production.json

OUT=build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
cp -f "$OUT" ./AshlarLawyer-test-firebase-arm64.apk
ls -lh "$OUT" ./AshlarLawyer-test-firebase-arm64.apk
echo ""
echo "Install: adb install -r AshlarLawyer-test-firebase-arm64.apk"
echo "Firebase Console: Authentication → Phone enabled + SHA-1 on Android app."