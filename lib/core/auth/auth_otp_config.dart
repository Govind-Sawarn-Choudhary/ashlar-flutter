import 'package:ashlar_lawyer_hub/core/config/app_env.dart';
import 'package:ashlar_lawyer_hub/firebase_options.dart';

/// Login OTP provider: legacy backend SMS simulation vs Firebase Phone Auth.
abstract final class AuthOtpConfig {
  /// When true, the app sends/verifies OTP via Firebase Auth, then exchanges
  /// the Firebase ID token at `POST /api/auth/verify-otp` (same JWT response).
  static bool get useFirebasePhoneAuth =>
      AppEnv.resolve('USE_FIREBASE_PHONE_AUTH').toLowerCase() == 'true' &&
      DefaultFirebaseOptions.isConfigured;

  /// When set (e.g. `8521429014`), this number uses backend staging OTP (`123456`)
  /// even in Firebase builds. All other numbers use Firebase real SMS.
  static String get _stagingTestPhone =>
      AppEnv.resolve('STAGING_TEST_PHONE');

  static bool useLegacyOtpForPhone(String phone10) {
    if (!useFirebasePhoneAuth) {
      return true;
    }
    final test = _stagingTestPhone.trim();
    if (test.isEmpty || test.length != 10) {
      return false;
    }
    return phone10.trim() == test;
  }
}