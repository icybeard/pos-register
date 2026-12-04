/// Reads a field from a server JSON map.
///
/// The central server serialises snake_case (`id`, `name`, `cashier_id`),
/// while older code paths and the local standalone store use PascalCase
/// (`ID`, `Name`, `CashierID`). Look up the snake_case key first and fall
/// back to its PascalCase twin, so both shapes read the same.
Object? jsonField(Map<String, dynamic> map, String snakeKey) {
  if (map.containsKey(snakeKey)) return map[snakeKey];
  return map[pascalKey(snakeKey)];
}

/// String value of [snakeKey], or [fallback] when it is missing or not a
/// string.
String jsonString(Map<String, dynamic> map, String snakeKey,
    [String fallback = '']) {
  final v = jsonField(map, snakeKey);
  return v is String ? v : fallback;
}

/// `cashier_id` → `CashierID`, `opened_at` → `OpenedAt`, `id` → `ID`.
String pascalKey(String snakeKey) => snakeKey
    .split('_')
    .where((p) => p.isNotEmpty)
    .map((p) => p == 'id' ? 'ID' : '${p[0].toUpperCase()}${p.substring(1)}')
    .join();
