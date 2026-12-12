import 'package:ashlar_lawyer_hub/core/auth/auth_otp_config.dart';
import 'package:ashlar_lawyer_hub/core/auth/firebase_phone_auth_service.dart';
/// Sends login OTP (Firebase or legacy backend).
Future<void> sendLoginOtp({
  required String phone10,
  required Future<void> Function() legacySendOtp,
}) async {
  if (AuthOtpConfig.useFirebasePhoneAuth) {
    FirebasePhoneAuthService.instance.reset();
    await FirebasePhoneAuthService.instance.sendOtp(phone10);
    return;
  }
  await legacySendOtp();
}

/// Verifies login and returns Firebase [idToken] when using Firebase Phone Auth.
Future<String?> verifyLoginOtpAndMaybeGetFirebaseIdToken({
  required String phone10,
  required String otp6,
}) async {
  if (!AuthOtpConfig.useFirebasePhoneAuth) {
    return null;
  }
  final auto = await FirebasePhoneAuthService.instance.tryFinishAutoVerification();
  if (auto != null && auto.isNotEmpty) {
    return auto;
  }
  return FirebasePhoneAuthService.instance.signInAndGetIdToken(otp6);
}