String normalizeVersion(String raw) {
  var cleaned = raw.trim();
  if (cleaned.startsWith('v') || cleaned.startsWith('V')) {
    cleaned = cleaned.substring(1);
  }
  final plusIndex = cleaned.indexOf('+');
  if (plusIndex != -1) {
    cleaned = cleaned.substring(0, plusIndex);
  }
  final dashIndex = cleaned.indexOf('-');
  if (dashIndex != -1) {
    cleaned = cleaned.substring(0, dashIndex);
  }
  return cleaned.trim();
}

List<int> _parseSemVer(String version) {
  final parts = normalizeVersion(version).split('.');
  return List<int>.generate(3, (index) {
    if (index >= parts.length) return 0;
    return int.tryParse(parts[index].trim()) ?? 0;
  });
}

bool isNewerVersion(String remote, String current) {
  final normalizedRemote = normalizeVersion(remote);
  if (normalizedRemote.isEmpty) return false;

  final remoteParts = _parseSemVer(normalizedRemote);
  final currentParts = _parseSemVer(current);

  for (var i = 0; i < 3; i++) {
    if (remoteParts[i] > currentParts[i]) return true;
    if (remoteParts[i] < currentParts[i]) return false;
  }
  return false;
}
