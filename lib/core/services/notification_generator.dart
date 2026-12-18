class NotificationIdGenerator {
  NotificationIdGenerator._();

  static const int dailySummaryId = 0x7ffffffe;

  /// Stable 32-bit FNV-1a hash
  static int fromUserId(String userId) {
    const int fnvPrime = 0x01000193;
    const int offsetBasis = 0x811C9DC5;

    int hash = offsetBasis;

    for (final codeUnit in userId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * fnvPrime) & 0x7fffffff;
    }

    return hash;
  }

  static int reminderId(String userId) {
    return fromUserId(userId);
  }

  static int expiredId(String userId) {
    return fromUserId(userId) + 1;
  }
}
