import 'dart:io';

import 'package:equatable/equatable.dart';

enum SyncCoordinatorStep {
  sendingManifest,
  mergingRecords,
  transferringImages,
  completing,
}

class SyncProgress extends Equatable {
  final SyncCoordinatorStep step;
  final int imagesReceived;
  final int imagesExpected;

  const SyncProgress({
    required this.step,
    this.imagesReceived = 0,
    this.imagesExpected = 0,
  });

  @override
  List<Object?> get props => [step, imagesReceived, imagesExpected];
}

class SyncSummary extends Equatable {
  final int added;
  final int updated;
  final int deleted;
  final int unchanged;
  final int imagesSynced;

  const SyncSummary({
    required this.added,
    required this.updated,
    required this.deleted,
    required this.unchanged,
    required this.imagesSynced,
  });

  @override
  List<Object?> get props => [added, updated, deleted, unchanged, imagesSynced];
}

/// Mutable per-session state tracked while a sync handshake runs.
class SyncSessionState {
  final String endpointId;
  final Directory tempDir;
  final void Function(SyncProgress progress)? onProgress;

  final Map<String, Map<String, dynamic>> pendingFileMetas = {};
  final Map<String, String> receivedFilesByPayloadId = {};
  final Set<String> trackedReceivedTempFiles = {};
  final Set<String> expectedSentImages = {};
  final Set<String> receivedImageNames = {};

  bool manifestMerged = false;
  bool sentAllRequestedImages = false;
  bool remoteImagesDone = false;
  bool sentAck = false;
  bool remoteAcked = false;

  int added = 0;
  int updated = 0;
  int deleted = 0;
  int unchanged = 0;
  int imagesSynced = 0;
  int requestedImagesCount = 0;

  SyncSessionState({
    required this.endpointId,
    required this.tempDir,
    this.onProgress,
  });

  bool get localDone =>
      manifestMerged &&
      remoteImagesDone &&
      receivedImageNames.containsAll(expectedSentImages);

  bool get localAndSentDone => localDone && sentAllRequestedImages;

  int get expectedImageTotal => expectedSentImages.isNotEmpty
      ? expectedSentImages.length
      : requestedImagesCount;

  SyncSummary buildSummary() => SyncSummary(
    added: added,
    updated: updated,
    deleted: deleted,
    unchanged: unchanged,
    imagesSynced: imagesSynced,
  );
}
