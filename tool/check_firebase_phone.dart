// Verifies google-services.json is ready for Firebase Phone Auth (real SMS).
// Usage: dart run tool/check_firebase_phone.dart

import 'dart:convert';
import 'dart:io';

void main() {
  final file = File('android/app/google-services.json');
  if (!file.existsSync()) {
    stderr.writeln('Missing android/app/google-services.json');
    exit(1);
  }
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final clients = json['client'] as List<dynamic>? ?? [];
  if (clients.isEmpty) {
    stderr.writeln('google-services.json has no clients.');
    exit(1);
  }
  final client = clients.first as Map<String, dynamic>;
  final oauth = client['oauth_client'] as List<dynamic>? ?? [];
  final package =
      (client['client_info'] as Map?)?['android_client_info']?['package_name'];

  stdout.writeln('Package: $package');
  if (oauth.isEmpty) {
    stderr.writeln('');
    stderr.writeln('NOT READY for real SMS: oauth_client is [].');
    stderr.writeln('Fix in Firebase Console (project ashlarlawyer):');
    stderr.writeln('  1. Authentication → Sign-in method → Phone → Enable');
    stderr.writeln('  2. Project settings → Android app → Add SHA-1 and SHA-256');
    stderr.writeln('  3. Download new google-services.json → android/app/');
    stderr.writeln('');
    stderr.writeln('Then: flutter run --dart-define-from-file=env.production.json');
    stderr.writeln('Use a physical phone (not emulator) for SMS.');
    exit(2);
  }
  stdout.writeln('oauth_client entries: ${oauth.length}');
  stdout.writeln('OK — rebuild with env.production.json and test on a real device.');
}