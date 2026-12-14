// Run `flutterfire configure` or set dart-defines to enable FCM.
// See flutter/FIREBASE_SETUP.md

import 'package:ashlar_lawyer_hub/core/config/app_env.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static bool get isConfigured {
    return AppEnv.resolve('FIREBASE_PROJECT_ID').isNotEmpty;
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Ashlar mobile app does not target web for FCM.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static FirebaseOptions get android => FirebaseOptions(
        apiKey: AppEnv.resolve('FIREBASE_ANDROID_API_KEY'),
        appId: AppEnv.resolve('FIREBASE_ANDROID_APP_ID'),
        messagingSenderId: AppEnv.resolve('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: AppEnv.resolve('FIREBASE_PROJECT_ID'),
      );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY', defaultValue: ''),
    appId: String.fromEnvironment('FIREBASE_IOS_APP_ID', defaultValue: ''),
    messagingSenderId: String.fromEnvironment(
      'FIREBASE_MESSAGING_SENDER_ID',
      defaultValue: '',
    ),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: ''),
    iosBundleId: 'com.ashlarlawyerhub.ashlarLawyerHub',
  );
}