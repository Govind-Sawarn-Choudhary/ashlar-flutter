# Your one-time checklist (not in git / not automatable here)

Ashlar team completes these; code + VPS deploy is in git docs.

## A. Firebase project `ashlarlawyer`

1. **Authentication** → Get started → **Phone** → Enable.
2. **Project settings** → Android `com.ashlarlawyerhub.ashlar_lawyer_hub` → add fingerprints:
   - Debug SHA-1: `C8:08:D8:CD:26:71:D8:D2:DE:D5:2F:7C:AD:B4:56:83:77:0D:ED:A5`
   - Debug SHA-256: `6A:A7:85:16:E7:1B:39:31:BB:B8:3F:F6:09:E2:6E:59:F8:4C:30:ED:A6:D4:4D:87:93:F9:4C:BE:8D:21:9B:48`
   - Later add **release/upload** keystore SHA from `./gradlew signingReport`.
3. **Service accounts** → Generate **new private key** → save as `backend/.firebase-service-account.json` on your Mac (do not commit).
4. On Mac (valid key only):

   ```bash
   cd backend && npm install && node scripts/firebase_sync_android_phone.mjs
   cd ../flutter && dart run tool/check_firebase_phone.dart
   ```

   Must show `OK` and `oauth_client` not empty. Commit updated `google-services.json` in `ashlar-flutter` if changed.

5. Optional: Blaze billing for production SMS volume.

## B. VPS `.env`

See `ashlar-backend` → **`VPS_MANUAL_SETUP.md`**. You paste secrets on server only.

## C. OTP behaviour (after Firebase is fixed)

| Phone | OTP source |
|-------|------------|
| **`8521429014`** (`STAGING_TEST_PHONE` in `env.production.json`) | Backend staging — always **`123456`**, no SMS |
| **Any other 10-digit number** | **Firebase real SMS** (Google sends OTP) |

Server must keep `OTP_MODE=staging` and `TEMP_OTP_CODE=123456` for the test number path.

If **new numbers** still get no SMS, `google-services.json` is not ready — run `dart run tool/check_firebase_phone.dart` (must be **OK**). VPS deploy alone does **not** fix app-side Firebase.

## D. Test real SMS

Physical phone + USB:

```bash
cd flutter
flutter run --dart-define-from-file=env.production.json
```

Emulator without Firebase: `env.emulator.json` → any number, OTP `123456`.