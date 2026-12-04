// Search and scan against the register's own catalog (salesCatalogProvider).
// The legacy product routes are not configured on the mock: any call to them
// would throw, which proves the local path is the one used.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_system/features/sales/controllers/sales_controller.dart';
import 'package:pos_system/services/products/product_catalog_service.dart';

import '../../../mocks/mock_api_client.dart';

class _FakeCatalog implements ProductCatalogService {
  _FakeCatalog(this.entries);
  final List<ProductCatalogEntry> entries;

  @override
  Future<List<ProductCatalogEntry>> list({String? storeId, bool includeInactive = false}) async =>
      entries.where((e) => includeInactive || e.isActive).toList();

  @override
  Future<ProductCatalogEntry?> findByBarcode(String barcode) async {
    for (final e in entries) {
      if (e.barcodeGtin == barcode) return e;
    }
    return null;
  }

  @override
  Future<List<ProductCatalogEntry>> search(String query, {int limit = 20}) async => entries
      .where((e) => e.isActive && e.name.toLowerCase().contains(query.toLowerCase()))
      .take(limit)
      .toList();
}

const _bread = ProductCatalogEntry(
  id: 'p-bread',
  name: 'Хлеб',
  barcodeGtin: '4870000000017',
  ntin: '0000000000017',
  salePriceTiyin: 25000,
  saleUnit: 'pcs',
  isWeighted: false,
  vatRate: 12,
  isActive: true,
);

const _retired = ProductCatalogEntry(
  id: 'p-old',
  name: 'Кефир',
  barcodeGtin: '4870000000031',
  salePriceTiyin: 30000,
  saleUnit: 'pcs',
  isWeighted: false,
  vatRate: 12,
  isActive: false,
);

void main() {
  late MockApiClient api;

  ProviderContainer makeContainer(ProductCatalogService? catalog) => ProviderContainer(overrides: [
        salesApiClientProvider.overrideWithValue(api),
        salesCatalogProvider.overrideWithValue(catalog),
      ]);

  setUp(() => api = MockApiClient());

  test('scan of a known barcode adds the product from the local catalog', () async {
    final c = makeContainer(_FakeCatalog([_bread]));
    addTearDown(c.dispose);

    await c.read(salesControllerProvider.notifier).scanBarcode('4870000000017');

    final s = c.read(salesControllerProvider);
    expect(s.items, hasLength(1));
    expect(s.items.single.productId, 'p-bread');
    expect(s.items.single.basePrice, 25000);
    expect(s.items.single.vatRate, 12);
    expect(s.error, isNull);
  });

  test('scan of an unknown barcode falls back to the national catalogue', () async {
    String? asked;
    api.onNktSearchByGTIN = (gtin) async {
      asked = gtin;
      return {'products': <Map<String, dynamic>>[]};
    };
    final c = makeContainer(_FakeCatalog([_bread]));
    addTearDown(c.dispose);

    await c.read(salesControllerProvider.notifier).scanBarcode('4870000099999');

    expect(asked, '4870000099999');
    final s = c.read(salesControllerProvider);
    expect(s.items, isEmpty);
    expect(s.error, contains('не найден'));
  });

  test('scan of a retired product says so instead of adding it', () async {
    final c = makeContainer(_FakeCatalog([_retired]));
    addTearDown(c.dispose);

    await c.read(salesControllerProvider.notifier).scanBarcode('4870000000031');

    final s = c.read(salesControllerProvider);
    expect(s.items, isEmpty);
    expect(s.error, contains('Кефир'));
  });

  test('search returns local rows in the shape the results overlay reads', () async {
    final c = makeContainer(_FakeCatalog([_bread, _retired]));
    addTearDown(c.dispose);

    await c.read(salesControllerProvider.notifier).searchProduct('хлеб');

    final rows = c.read(salesControllerProvider).searchResults;
    expect(rows, hasLength(1));
    expect(rows.single['ID'], 'p-bread');
    expect(rows.single['Name'], 'Хлеб');
    expect(rows.single['SalePrice'], 25000);
    expect(rows.single['SaleUnit'], 'pcs');
    expect(rows.single['VATRate'], 12);
  });

  test('a catalog supplied after the controller was built is used', () async {
    // The POS screen can build the controller before the register knows its
    // tenant; main.dart then swaps in the catalog. The controller must see it.
    final catalog = StateProvider<ProductCatalogService?>((ref) => null);
    final c = ProviderContainer(overrides: [
      salesApiClientProvider.overrideWithValue(api),
      salesCatalogProvider.overrideWith((ref) => ref.watch(catalog)),
    ]);
    addTearDown(c.dispose);
    final controller = c.read(salesControllerProvider.notifier);

    c.read(catalog.notifier).state = _FakeCatalog([_bread]);
    await controller.scanBarcode('4870000000017');

    expect(c.read(salesControllerProvider).items, hasLength(1));
  });
}
