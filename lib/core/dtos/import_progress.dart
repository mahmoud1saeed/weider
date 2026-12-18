class ImportProgress {
  final String message;
  final int current;
  final int total;

  const ImportProgress({
    required this.message,
    required this.current,
    required this.total,
  });

  bool get isIndeterminate => total <= 0;

  double? get value {
    if (isIndeterminate) return null;

    return current / total;
  }
}
