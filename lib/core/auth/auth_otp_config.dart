import 'package:ashlar_lawyer_hub/firebase_options.dart';

/// Login OTP provider: legacy backend SMS simulation vs Firebase Phone Auth.
abstract final class AuthOtpConfig {
  static const _useFirebaseFlag = String.fromEnvironment(
    'USE_FIREBASE_PHONE_AUTH',
    defaultValue: '',
  );

  /// When true, the app sends/verifies OTP via Firebase Auth, then exchanges
  /// the Firebase ID token at `POST /api/auth/verify-otp` (same JWT response).
  static bool get useFirebasePhoneAuth =>
      _useFirebaseFlag.toLowerCase() == 'true' &&
      DefaultFirebaseOptions.isConfigured;
}