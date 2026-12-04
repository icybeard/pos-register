import '../services/api_client.dart';
import '../services/central_client.dart';

/// The two HTTP calls sync needs. [SyncWorker] and [SyncPuller] talk to the
/// server through this so the app can use the same signed-in session as every
/// other screen ([ApiClientSyncTransport]) while tests keep using a
/// [CentralClient] with a mock adapter ([CentralClientSyncTransport]).
///
/// Both methods return the decoded JSON body and throw on any non-2xx
/// response or network error; the worker and puller treat a throw as a
/// transient failure and retry on the next tick.
abstract interface class SyncTransport {
  /// `POST /api/sync/push` with `{device_id, batch_id, entries}`.
  Future<Map<String, dynamic>> push(Map<String, dynamic> body);

  /// `GET /api/sync/pull` with `tables`, `limit` and an optional `since`.
  Future<Map<String, dynamic>> pull(Map<String, dynamic> query);
}

/// Sync over [CentralClient] (Dio, token store with refresh interceptor).
class CentralClientSyncTransport implements SyncTransport {
  CentralClientSyncTransport(this._client);

  final CentralClient _client;

  @override
  Future<Map<String, dynamic>> push(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>('/api/sync/push', body: body);
    return resp.data ?? const {};
  }

  @override
  Future<Map<String, dynamic>> pull(Map<String, dynamic> query) async {
    final resp = await _client.get<Map<String, dynamic>>('/api/sync/pull', query: query);
    return resp.data ?? const {};
  }
}

/// Sync over the app's [ApiClient], using the register's device token from
/// the shared [AuthSession] (in memory, refreshed on 401). This is the one
/// the running app uses: it works even where the platform keychain is not
/// available, since the session keeps the tokens it was given in memory.
class ApiClientSyncTransport implements SyncTransport {
  ApiClientSyncTransport(this._api);

  final ApiClient _api;

  @override
  Future<Map<String, dynamic>> push(Map<String, dynamic> body) => _api.syncPushBatch(body);

  @override
  Future<Map<String, dynamic>> pull(Map<String, dynamic> query) =>
      _api.syncPullPage({for (final e in query.entries) e.key: '${e.value}'});
}
