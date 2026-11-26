import 'package:app_client/app_client.dart';
import 'package:fespalier_http/fespalier_http.dart';
import 'package:fespalier_transport/fespalier_transport.dart';
import 'package:flutter_riverpod/misc.dart';

const String _defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8080',
);

/// Runs before [App] mounts; configures the generated [app_client] providers
/// over Fespalier's [HttpClientTransport].
Future<List<Override>> startup() async {
  final transport = PortalTransport(
    WriteGuardTransport(HttpClientTransport()),
  );
  return <Override>[
    appClientTransportProvider.overrideWithValue(transport),
    appClientBaseUriProvider.overrideWithValue(Uri.parse(_defaultApiBaseUrl)),
    appClientBasePathProvider.overrideWithValue(''),
  ];
}
