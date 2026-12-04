import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/data/database.dart';
import 'package:pos_system/data/repositories/stock_movement_repository.dart';
import 'package:pos_system/sync/sync_puller.dart';
import 'package:pos_system/sync/sync_transport.dart';

class _OnePage implements SyncTransport {
  _OnePage(this.entries);

  final List<Map<String, dynamic>> entries;
  bool served = false;

  @override
  Future<Map<String, dynamic>> pull(Map<String, dynamic> query) async {
    if (served) return {'entries': const <Map<String, dynamic>>[], 'next_cursor': 'c1', 'has_more': false};
    served = true;
    return {'entries': entries, 'next_cursor': 'c1', 'has_more': false};
  }

  @override
  Future<Map<String, dynamic>> push(Map<String, dynamic> body) => throw UnimplementedError();
}

Map<String, dynamic> movement(String uuid, {String? storeId, int delta = 5, String reason = 'delivery'}) => {
      'table': 'stock_movements',
      'op': 'insert',
      'server_seq': 1,
      'uuid': uuid,
      'payload_json': jsonEncode({
        'client_uuid': uuid,
        'store_id': storeId,
        'product_id': 'prod-1',
        'delta': delta,
        'reason': reason,
        'device_id': 'central',
        'created_at': '2026-12-04T19:00:00.000000+00:00',
      }),
      'originating_device_id': 'central',
      'created_at': '2026-12-04T19:00:00Z',
    };

void main() {
  const tenantId = '11111111-1111-1111-1111-111111111111';
  late AppDatabase db;
  late StockMovementRepository stock;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    stock = StockMovementRepository(db, tenantId: tenantId, deviceId: 'reg-1');
  });

  tearDown(() async => db.close());

  test('stock_movements is a watched table', () {
    expect(SyncPuller.watchedTables, contains('stock_movements'));
  });

  test('a pulled delivery becomes stock on hand', () async {
    final puller = SyncPuller(db: db, transport: _OnePage([movement('m1')]), tenantId: tenantId);

    await puller.pullOnce();

    expect(await stock.trackedQuantityOnHand('prod-1'), 5);
  });

  test('the echo of a movement this register already has is not counted twice', () async {
    final uuid = await stock.record(productId: 'prod-1', delta: -1, reason: StockMovementReason.sale);
    final puller = SyncPuller(
      db: db,
      transport: _OnePage([movement(uuid, delta: -1, reason: 'sale'), movement('m2')]),
      tenantId: tenantId,
    );

    final r = await puller.pullOnce();

    expect(r.isOk, isTrue);
    expect(await stock.quantityOnHand('prod-1'), 4);
  });

  test("another store's movements are left out", () async {
    final puller = SyncPuller(
      db: db,
      transport: _OnePage([movement('mine', storeId: 'store-a'), movement('theirs', storeId: 'store-b', delta: 50)]),
      tenantId: tenantId,
      storeId: 'store-a',
    );

    await puller.pullOnce();

    expect(await stock.quantityOnHand('prod-1', storeId: 'store-a'), 5);
    final rows = await db.select(db.stockMovementsTable).get();
    expect(rows.map((r) => r.clientUuid), ['mine']);
  });
}
