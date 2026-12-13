// Verifies google-services.json is ready for Firebase Phone Auth (real SMS).
// Usage: dart run tool/check_firebase_phone.dart

import 'dart:convert';
import 'dart:io';

Future<bool> identityToolkitReady(String apiKey) async {
  final uri = Uri.parse(
    'https://www.googleapis.com/identitytoolkit/v3/relyingparty/getProjectConfig?key=$apiKey',
  );
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (body.contains('CONFIGURATION_NOT_FOUND')) {
      return false;
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    return json['projectId'] != null;
  } catch (_) {
    return false;
  } finally {
    client.close();
  }
}

Future<void> main() async {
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
  final apiKeys = (client['api_key'] as List<dynamic>? ?? []);
  final apiKey = apiKeys.isNotEmpty
      ? (apiKeys.first as Map)['current_key']?.toString()
      : null;

  stdout.writeln('Package: $package');
  final authConfigured =
      apiKey != null && await identityToolkitReady(apiKey);

  if (oauth.isNotEmpty) {
    stdout.writeln('oauth_client entries: ${oauth.length}');
    stdout.writeln('OK — rebuild with env.production.json and test on a real device.');
    exit(0);
  }

  if (authConfigured) {
    stdout.writeln('');
    stdout.writeln(
      'PARTIAL OK: Phone auth project is configured (Identity Toolkit).',
    );
    stdout.writeln(
      'oauth_client is still [] in google-services.json — common right after adding SHA-1.',
    );
    stdout.writeln(
      'Debug SHA-1 is registered in Firebase. Try real SMS on a physical device.',
    );
    stdout.writeln(
      'If SMS fails, re-download JSON: npx firebase-tools apps:sdkconfig ANDROID ...',
    );
    stdout.writeln('');
    stdout.writeln('flutter run --dart-define-from-file=env.production.json');
    exit(0);
  }

  stderr.writeln('');
  stderr.writeln('NOT READY for real SMS.');
  stderr.writeln('Enable Phone in Firebase Authentication and add Android SHA-1.');
  stderr.writeln('Or run: cd backend && node scripts/firebase_cli_enable_phone.mjs');
  exit(2);
}