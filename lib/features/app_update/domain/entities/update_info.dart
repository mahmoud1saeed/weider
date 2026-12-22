const String kGitHubRepo = 'mahmoud1saeed/weider';

class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.releaseNotes,
    required this.apkUrl,
    required this.releasePageUrl,
  });

  final String version;
  final String releaseNotes;
  final String apkUrl;
  final String releasePageUrl;
}
