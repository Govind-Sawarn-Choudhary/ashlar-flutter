# Ashlar Lawyer Hub — device testing checklist

## 1. Firebase Console (one-time)

Project: **ashlarlawyer**

1. **Authentication** → Sign-in method → **Phone** → Enable  
2. **Project settings** → Your Android app `com.ashlarlawyerhub.ashlar_lawyer_hub`  
   - Add **SHA-1** for debug and release keystores:
     ```bash
     cd flutter/android && ./gradlew signingReport
     ```
   - Current **debug SHA-1** (this Mac): `C8:08:D8:CD:26:71:D8:D2:DE:D5:2F:7C:AD:B4:56:83:77:0D:ED:A5`
3. `google-services.json` in `flutter/android/app/` — after adding SHA fingerprints, **re-download** from Firebase. The file must include non-empty `oauth_client` entries (if `oauth_client` is `[]`, Phone OTP fails with *internal error / CONFIGURATION_NOT_FOUND*).
   - **SHA-256** (debug): `6A:A7:85:16:E7:1B:39:31:BB:B8:3F:F6:09:E2:6E:59:F8:4C:30:ED:A6:D4:4D:87:93:F9:4C:BE:8D:21:9B:48`
4. **Android emulator (optional):** Firebase SMS is flaky on emulators. Use backend staging OTP instead:
   ```bash
   flutter run -d emulator-5554 --dart-define-from-file=env.emulator.json
   ```
   Then OTP is always **`123456`** (server `OTP_MODE=staging`).

## 2. Backend (VPS `160.191.14.97:8080`)

Firebase Phone login needs **Firebase Admin** on the server (same as FCM):

```bash
cd backend
# Either .firebase-service-account.json in this folder (auto-loaded), or:
bash scripts/vps-set-firebase-env.sh
pm2 restart ashlar-api
```

Verify:

```bash
curl -s http://160.191.14.97:8080/health
# expect: "firebasePhoneLogin": true, "pushEnabled": true
```

Deploy latest backend from GitHub:

```bash
cd /path/to/ashlar-backend   # git clone https://github.com/Govind-Sawarn-Choudhary/ashlar-backend.git
bash scripts/vps-git-pull-deploy.sh
```

(Service account JSON is **not** in git — copy `backend/.firebase-service-account.json` to the VPS once if missing.)

## 3. Flutter env

```bash
cd flutter
dart run tool/sync_firebase_env.dart   # sets USE_FIREBASE_PHONE_AUTH=true
```

Files ready for testing:

- `env.production.json` — release APK  
- `env.json` — same flags for local runs  

## 4. Quick server + app

**Server:** `git pull` in ashlar-backend → `bash scripts/vps-git-pull-deploy.sh` (see `backend/SERVER_UPDATE.md`).

**App:** pull ashlar-flutter → build with `env.production.json` or use a release APK built with Firebase flags.

## 5. Build & install (physical phone)

```bash
cd flutter
./tool/prepare_test_build.sh
adb install -r AshlarLawyer-test-firebase-arm64.apk
```

Or from VS Code/Cursor: launch config **Flutter (live API)** (uses `env.production.json`).

## 5. Test flows

| Flow | Steps |
|------|--------|
| User login (Firebase) | Role → User → phone → SMS OTP → home |
| Lawyer login | Role → Lawyer → phone → SMS OTP → onboarding or dashboard |
| Legacy OTP (fallback) | Build **without** `USE_FIREBASE_PHONE_AUTH` + server `OTP_MODE=staging` → OTP `123456` |
| Booking | Lawyers → card → book → pay → My appointments |
| Call | Join consultation from appointments (both roles) |

## 6. Troubleshooting

| Issue | Fix |
|-------|-----|
| `Firebase phone login is not configured on the server` | VPS: service account + restart API; check `/health` |
| `internal error` / `CONFIGURATION_NOT_FOUND` | Phone auth off in Firebase, or SHA not added → `oauth_client: []` in `google-services.json` — re-download JSON after SHA |
| `invalid app credential` / no SMS | SHA-1 missing in Firebase; wrong `google-services.json` |
| `OTP session expired` | Resend OTP; don’t hot-restart between send and verify |
| Still gets `123456` only | APK built without `env.production.json` or `USE_FIREBASE_PHONE_AUTH` false |

Challan OTP remains **backend** (`/api/user/challan/*`), not Firebase Phone Auth.