import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/core/utils/json_field.dart';

void main() {
  group('pascalKey', () {
    test('maps snake_case to the legacy PascalCase keys', () {
      expect(pascalKey('id'), 'ID');
      expect(pascalKey('name'), 'Name');
      expect(pascalKey('cashier_id'), 'CashierID');
      expect(pascalKey('opened_at'), 'OpenedAt');
    });
  });

  group('jsonString', () {
    test('reads the server snake_case shape', () {
      final m = <String, dynamic>{'id': 'a1', 'name': 'Айгерим', 'role': 'cashier'};
      expect(jsonString(m, 'id'), 'a1');
      expect(jsonString(m, 'name'), 'Айгерим');
    });

    test('falls back to the PascalCase shape of the local store', () {
      final m = <String, dynamic>{'ID': 'b2', 'Name': 'Ерлан', 'Login': 'erlan'};
      expect(jsonString(m, 'id'), 'b2');
      expect(jsonString(m, 'login'), 'erlan');
    });

    test('returns the fallback for missing or non-string values', () {
      final m = <String, dynamic>{'shift_number': 3};
      expect(jsonString(m, 'role', 'cashier'), 'cashier');
      expect(jsonString(m, 'shift_number'), '');
      expect(jsonField(m, 'shift_number'), 3);
    });
  });
}
