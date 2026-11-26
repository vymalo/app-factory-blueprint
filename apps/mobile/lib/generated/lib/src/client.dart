import 'fespalier_transport.dart';
import 'models/app_item.dart';
import 'package:fespalier_transport/fespalier_transport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'procedures.dart';
import 'runtime.dart';

class AppClientCratestackClient {
  AppClientCratestackClient(this._adapter, {this.basePath = '/api'});

  final CratestackClientAdapter _adapter;
  final String basePath;

  Future<Object?> execute(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? queryParameters,
    CratestackCallOptions? options,
  }) {
    return _adapter.execute(
      CratestackRequest(
        method: method,
        path: '$basePath$path',
        queryParameters: queryParameters,
        body: body,
      ),
      options: options,
    );
  }

  AppItemApi get appItems => AppItemApi(this);
  ProceduresApi get procedures => ProceduresApi(this);
}

/// The transport every generated call sends through: your `fespalier_transport`
/// chain. No default; the app provides it once.
///
/// ```dart
/// ProviderScope(
///   overrides: [
///     appClientTransportProvider.overrideWith(
///       (ref) => SessionTransport(
///         WriteGuardTransport(HttpClientTransport(client)),
///         ref.watch(credentialsProvider),
///       ),
///     ),
///     appClientBaseUriProvider.overrideWithValue(
///       Uri.parse('https://api.example.com'),
///     ),
///   ],
///   child: const MyApp(),
/// )
/// ```
final appClientTransportProvider = Provider<HttpTransport>((ref) {
  throw UnimplementedError('Override appClientTransportProvider with your fespalier_transport chain before reading the generated CrateStack client.');
});

/// The server's origin, with an optional path prefix, that request paths are
/// joined onto: `https://api.example.com` or `https://example.com/v1`. No
/// default.
final appClientBaseUriProvider = Provider<Uri>((ref) {
  throw UnimplementedError('Override appClientBaseUriProvider with the server\'s origin before reading the generated CrateStack client.');
});

/// Compact wire keys (opt-in): `null` keeps the wire named. Override it with
/// the hooks built from `cratestackKeyTables` to put CBOR calls on integer
/// keys:
///
/// ```dart
/// final keys = await createCompactKeys(cratestackKeyTables);
/// appClientCompactProvider.overrideWithValue(
///   CratestackCompactHooks(
///     toCompact: keys.toCompact,
///     fromCompact: keys.fromCompact,
///     selector: keys.selector,
///   ),
/// )
/// ```
final appClientCompactProvider = Provider<CratestackCompactHooks?>((ref) => null);

/// The adapter every generated API sends through: the HTTP adapter over
/// [appClientTransportProvider]. Override it only to change the wire
/// format or to use another adapter.
final appClientAdapterProvider = Provider<CratestackClientAdapter>((ref) {
  return CratestackHttpAdapter(
    CratestackFespalierTransport(ref.watch(appClientTransportProvider)),
    baseUri: ref.watch(appClientBaseUriProvider),
    compact: ref.watch(appClientCompactProvider),
  );
});

final appClientBasePathProvider = Provider<String>((ref) => '/api');

final appClientClientProvider = Provider<AppClientCratestackClient>((ref) {
  return AppClientCratestackClient(
    ref.watch(appClientAdapterProvider),
    basePath: ref.watch(appClientBasePathProvider),
  );
});
