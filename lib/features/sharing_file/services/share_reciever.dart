import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_handler/share_handler.dart';

import '../presentation/controllers/import_file/import_file_cubit.dart';

class ShareReceiver {
  static StreamSubscription<SharedMedia>? _subscription;

  static Future<void> start(BuildContext context) async {
    final initial = await ShareHandler.instance.getInitialSharedMedia();

    if (initial != null) {
      if (context.mounted) {
        await _handleSharedMedia(context, initial);
      }
    }

    _subscription = ShareHandler.instance.sharedMediaStream.listen((
      media,
    ) async {
      if (context.mounted) {
        await _handleSharedMedia(context, media);
      }
    });
  }

  static Future<void> _handleSharedMedia(
    BuildContext context,
    SharedMedia media,
  ) async {
    final attachment = media.attachments?.firstOrNull;
    if (attachment == null) return;

    final path = attachment.path;

    if (!path.toLowerCase().endsWith('.zip')) return;

    await context.read<ImportFileCubit>().importZipFile(sharedFilePath: path);
  }

  static void dispose() {
    _subscription?.cancel();
  }
}
