import '../../data/database.dart';
import '../api_client.dart';
import 'manager_override_service.dart';

/// Sends `{login, pin}` to central and returns the approval as an outcome.
typedef OverrideRequest = Future<Map<String, dynamic>> Function(String login, String pin);

/// The online half of [ManagerOverrideService]: central checks the manager's
/// PIN (`POST /api/register/override/verify`, device token), since PIN hashes
/// are kept off registers. Never throws: a lost connection or a server error
/// comes back as [OverrideResult.offline] so the dialog can say so.
class ServerOverrideCheck {
  ServerOverrideCheck(this._request, {required String tenantId}) : _tenantId = tenantId;

  final OverrideRequest _request;
  final String _tenantId;

  Future<ManagerOverrideOutcome> call(String login, String pin) async {
    try {
      final body = await _request(login, pin);
      return ManagerOverrideOutcome(result: OverrideResult.ok, user: _approver(body, login));
    } on ApiException catch (e) {
      return ManagerOverrideOutcome(result: _resultFor(e));
    } on Object {
      return const ManagerOverrideOutcome(result: OverrideResult.offline);
    }
  }

  static OverrideResult _resultFor(ApiException e) => switch (e.statusCode) {
        401 => OverrideResult.wrongPin,
        403 => e.body.contains('override_not_allowed') ? OverrideResult.insufficientRole : OverrideResult.offline,
        429 => OverrideResult.tooManyAttempts,
        _ => OverrideResult.offline,
      };

  /// Just enough of a user row for the caller to stamp `override_by_user_id`
  /// and show who approved. Not written to the users table.
  UserRow _approver(Map<String, dynamic> body, String login) {
    final now = DateTime.now().toUtc();
    return UserRow(
      id: body['user_id'] as String,
      tenantId: _tenantId,
      name: (body['name'] as String?) ?? login,
      login: login,
      role: (body['role'] as String?) ?? 'manager',
      isActive: true,
      createdAt: now,
      updatedAt: now,
    );
  }
}
