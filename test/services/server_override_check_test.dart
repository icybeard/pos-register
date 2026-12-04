import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/services/api_client.dart';
import 'package:pos_system/services/override/manager_override_service.dart';
import 'package:pos_system/services/override/server_override_check.dart';

void main() {
  const tenantId = 't-1';

  ServerOverrideCheck answering(Future<Map<String, dynamic>> Function() reply) =>
      ServerOverrideCheck((login, pin) => reply(), tenantId: tenantId);

  test('approval carries the approver for override_by_user_id', () async {
    final check = answering(() async => {'user_id': 'u-9', 'name': 'Менеджер', 'role': 'manager'});

    final out = await check('boss', '2222');

    expect(out.result, OverrideResult.ok);
    expect(out.user?.id, 'u-9');
    expect(out.user?.name, 'Менеджер');
    expect(out.user?.role, 'manager');
    expect(out.user?.tenantId, tenantId);
  });

  test('server answers map to the dialog results', () async {
    Future<OverrideResult> resultFor(int status, String body) async =>
        (await answering(() async => throw ApiException(status, body))('boss', '2222')).result;

    expect(await resultFor(401, '{"error_code":"invalid_credentials"}'), OverrideResult.wrongPin);
    expect(await resultFor(403, '{"error_code":"override_not_allowed"}'), OverrideResult.insufficientRole);
    expect(await resultFor(429, '{"error_code":"login_locked_out"}'), OverrideResult.tooManyAttempts);
    expect(await resultFor(503, 'down'), OverrideResult.offline);
  });

  test('no network → offline', () async {
    final check = answering(() async => throw const SocketException('no route'));

    expect((await check('boss', '2222')).result, OverrideResult.offline);
  });
}
