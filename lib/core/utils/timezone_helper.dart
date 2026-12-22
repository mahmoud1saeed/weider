import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

bool _tzInitialized = false;

/// Initializes the timezone database and configures [tz.local] to match
/// the device's current local offset instead of silently defaulting to UTC.
tz.Location configureLocalTimeZone({DateTime? referenceNow}) {
  if (!_tzInitialized) {
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  final now = referenceNow ?? DateTime.now();
  final targetOffsetMs = now.timeZoneOffset.inMilliseconds;
  final tzName = now.timeZoneName;
  final locations = tz.timeZoneDatabase.locations;

  // 1. Direct match by IANA name if available.
  final direct = locations[tzName];
  if (direct != null) {
    tz.setLocalLocation(direct);
    return direct;
  }

  // 2. Match by abbreviation + offset (preferring standard regional zones).
  tz.Location? fallbackOffsetMatch;
  for (final location in locations.values) {
    final zone = location.currentTimeZone;
    if (zone.offset != targetOffsetMs) continue;

    if (zone.abbreviation == tzName && !location.name.startsWith('Etc/')) {
      tz.setLocalLocation(location);
      return location;
    }

    fallbackOffsetMatch ??= !location.name.startsWith('Etc/') ? location : null;
  }

  fallbackOffsetMatch ??= locations.values.cast<tz.Location?>().firstWhere(
    (loc) => loc!.currentTimeZone.offset == targetOffsetMs,
    orElse: () => null,
  );

  final resolved = fallbackOffsetMatch ?? tz.getLocation('UTC');
  tz.setLocalLocation(resolved);
  return resolved;
}
