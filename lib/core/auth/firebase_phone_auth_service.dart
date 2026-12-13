import 'dart:async';

import 'package:ashlar_lawyer_hub/core/auth/auth_otp_config.dart';
import 'package:ashlar_lawyer_hub/core/network/api_exception.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase Phone Auth for login — SMS is sent by Google; backend still issues JWT.
class FirebasePhoneAuthService {
  FirebasePhoneAuthService._();

  static final FirebasePhoneAuthService instance = FirebasePhoneAuthService._();

  String? _verificationId;
  int? _forceResendingToken;

  static String e164India(String phone10) => '+91$phone10';

  bool get isReady => AuthOtpConfig.useFirebasePhoneAuth;

  Future<void> sendOtp(String phone10) async {
    if (!isReady) {
      throw ApiException('Firebase phone login is not configured in this build.');
    }

    final completer = Completer<void>();
    PhoneAuthCredential? autoCredential;

    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: e164India(phone10),
      forceResendingToken: _forceResendingToken,
      timeout: const Duration(seconds: 120),
      verificationCompleted: (credential) {
        autoCredential = credential;
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        if (!completer.isCompleted) {
          completer.completeError(ApiException(_userMessageForPhoneFailure(e)));
        }
      },
      codeSent: (verificationId, forceResendingToken) {
        _verificationId = verificationId;
        _forceResendingToken = forceResendingToken;
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId ??= verificationId;
      },
    );

    await completer.future;

    if (autoCredential != null) {
      _pendingAutoCredential = autoCredential;
    }
  }

  PhoneAuthCredential? _pendingAutoCredential;

  /// Returns a Firebase ID token after the user enters the SMS code (or auto-verify).
  Future<String> signInAndGetIdToken(String smsCode) async {
    final verificationId = _verificationId;
    if (_pendingAutoCredential == null &&
        (verificationId == null || verificationId.isEmpty)) {
      throw ApiException('OTP session expired. Request a new code.');
    }

    final credential = _pendingAutoCredential ??
        PhoneAuthProvider.credential(
          verificationId: verificationId!,
          smsCode: smsCode,
        );
    _pendingAutoCredential = null;

    try {
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final token = await userCred.user?.getIdToken();
      if (token == null || token.isEmpty) {
        throw ApiException('Firebase login failed — no token');
      }
      return token;
    } on FirebaseAuthException catch (e) {
      throw ApiException(e.message ?? 'Invalid OTP (${e.code})');
    }
  }

  /// On some Android devices SMS is auto-read — call before manual entry.
  Future<String?> tryFinishAutoVerification() async {
    final credential = _pendingAutoCredential;
    if (credential == null) {
      return null;
    }
    if (kDebugMode) {
      debugPrint('[FirebasePhoneAuth] using auto-verification credential');
    }
    return signInAndGetIdToken('');
  }

  void reset() {
    _verificationId = null;
    _forceResendingToken = null;
    _pendingAutoCredential = null;
  }

  static String _userMessageForPhoneFailure(FirebaseAuthException e) {
    final raw = '${e.message ?? ''} ${e.code}';
    if (raw.contains('CONFIGURATION_NOT_FOUND') ||
        (e.code == 'internal-error' &&
            raw.toLowerCase().contains('internal error'))) {
      return 'Firebase Phone Auth is not set up for this app yet. '
          'In Firebase Console (ashlarlawyer): Authentication → Phone → Enable, '
          'then Project settings → your Android app → add SHA-1 & SHA-256, '
          'download a new google-services.json into android/app/, and rebuild. '
          'On emulator you can run with env.emulator.json (OTP 123456 via server).';
    }
    if (e.code == 'invalid-app-credential' || e.code == 'app-not-authorized') {
      return 'App not authorized for SMS — add debug/release SHA-1 in Firebase and '
          'replace google-services.json.';
    }
    return e.message ?? 'Could not send OTP (${e.code})';
  }
}