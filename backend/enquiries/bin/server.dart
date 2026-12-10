import 'dart:io';

import 'package:enquiries/enquiries.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf_io.dart';

/// Configuration, all from the environment:
/// - `PORT` — set by Cloud Run.
/// - `GOOGLE_CLOUD_PROJECT` — the project whose Firestore holds enquiries.
/// - `ALLOWED_SOURCES` — comma-separated site slugs that may submit.
/// - `FIRESTORE_EMULATOR_HOST` — local runs only.
Future<void> main() async {
  final env = Platform.environment;
  final projectId = env['GOOGLE_CLOUD_PROJECT'] ?? 'gts-site';
  final sources = (env['ALLOWED_SOURCES'] ?? 'gts-home,gts-contact')
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet();

  final emulator = env['FIRESTORE_EMULATOR_HOST'];
  final store = emulator != null
      ? FirestoreEnquiryStore(
          client: _EmulatorClient(),
          projectId: projectId,
          rootUrl: 'http://$emulator/',
        )
      : FirestoreEnquiryStore(
          client: await clientViaApplicationDefaultCredentials(
            scopes: ['https://www.googleapis.com/auth/datastore'],
          ),
          projectId: projectId,
        );

  final server = await serve(
    buildHandler(store: store, sources: sources),
    InternetAddress.anyIPv4,
    int.parse(env['PORT'] ?? '8080'),
  );
  stdout.writeln(
    'enquiries listening on ${server.port} '
    '(project $projectId, sources ${sources.join(',')})',
  );
}

/// The emulator accepts any request bearing the `owner` token.
class _EmulatorClient extends http.BaseClient {
  final _inner = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['authorization'] = 'Bearer owner';
    return _inner.send(request);
  }
}
