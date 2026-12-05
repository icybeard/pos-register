/// Day boundaries in Almaty time (UTC+5, no DST), which is how the server
/// cuts analytics days. A "wall" [DateTime] here holds Almaty clock fields
/// and is only ever formatted with [almatyIso], never compared to now().
library;

const almatyOffset = Duration(hours: 5);

/// The current Almaty wall-clock time, whatever the till's own time zone.
DateTime almatyNow([DateTime? utcNow]) {
  final u = (utcNow ?? DateTime.now()).toUtc().add(almatyOffset);
  return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second);
}

/// Midnight of [wall]'s day.
DateTime almatyMidnight(DateTime wall) => DateTime(wall.year, wall.month, wall.day);

/// `2026-12-05T00:00:00+05:00` for an Almaty wall time.
String almatyIso(DateTime wall) {
  String p(int n, [int w = 2]) => n.toString().padLeft(w, '0');
  return '${p(wall.year, 4)}-${p(wall.month)}-${p(wall.day)}'
      'T${p(wall.hour)}:${p(wall.minute)}:${p(wall.second)}+05:00';
}
