class ImportProgress {
  final String message;
  final int current;
  final int total;

  const ImportProgress({
    required this.message,
    required this.current,
    required this.total,
  });

  double get value => current / total;
}
