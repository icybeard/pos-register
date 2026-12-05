import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../services/api_client.dart';
import '../l10n/app_localizations.dart';

/// A sentence a cashier can act on, instead of «Ошибка: ApiException(409): …».
/// The raw error is logged for support.
String friendlyError(AppLocalizations l, Object error) {
  debugPrint('friendlyError: $error');
  return switch (error) {
    SocketException() || TimeoutException() || HttpException() => l.errNoConnection,
    ApiException(statusCode: 0) => l.errNoConnection,
    ApiException(statusCode: 401 || 403) => l.errForbidden,
    ApiException(statusCode: 404) => l.errNotFound,
    ApiException(statusCode: 409) => l.errConflict,
    ApiException(statusCode: 400 || 422) => l.errInvalid,
    ApiException(statusCode: >= 500) => l.errServer,
    _ => l.errUnknown,
  };
}
