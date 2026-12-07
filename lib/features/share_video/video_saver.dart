import 'dart:io';

import 'package:flutter/services.dart';

/// Saves a generated MP4 video to the device's Movies library.
abstract final class VideoSaver {
  static const _channel = MethodChannel('app.tibyan/photos');

  static Future<void> save(File file) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Video saving is currently supported on Android.');
    }
    if (!await file.exists() || await file.length() == 0) {
      throw const FileSystemException('Video file is missing or empty');
    }

    final ok = await _channel.invokeMethod<bool>('saveVideo', {
      'path': file.path,
    });
    if (ok != true) {
      throw const FileSystemException('Video was not saved');
    }
  }
}
