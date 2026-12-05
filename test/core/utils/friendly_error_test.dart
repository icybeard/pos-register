import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/l10n/app_localizations_ru.dart';
import 'package:pos_system/core/utils/friendly_error.dart';
import 'package:pos_system/services/api_client.dart';

void main() {
  final l = AppLocalizationsRu();

  test('maps transport and status errors to sentences, never the raw text', () {
    expect(friendlyError(l, const SocketException('down')), l.errNoConnection);
    expect(friendlyError(l, ApiException(403, 'forbidden')), l.errForbidden);
    expect(friendlyError(l, ApiException(404, 'nf')), l.errNotFound);
    expect(friendlyError(l, ApiException(409, 'debt_settled')), l.errConflict);
    expect(friendlyError(l, ApiException(400, 'bad')), l.errInvalid);
    expect(friendlyError(l, ApiException(503, 'x')), l.errServer);
    expect(friendlyError(l, StateError('?')), l.errUnknown);
  });
}
