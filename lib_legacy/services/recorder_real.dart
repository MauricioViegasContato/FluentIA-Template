/*
  RecorderReal (example)

  This file shows a ready-to-use implementation using the `record` plugin.
  It is intentionally NOT imported by default to avoid build errors while the
  plugin is not added to `pubspec.yaml`.

  To enable real recording:
  1. Add to `pubspec.yaml`:
       record: ^4.4.4
  2. Run `flutter pub get`.
  3. Update `lib/services/recorder.dart`: set `useRealRecorder = true`.
  4. Optionally replace the mock class by importing this file or copy the
     implementation into `recorder.dart`.

  Notes:
  - On Android ensure `android/app/src/main/AndroidManifest.xml` includes
    `<uses-permission android:name="android.permission.RECORD_AUDIO" />`.
  - Test on a physical device if the emulator has no microphone.

  Example implementation (uncomment and adapt when ready):

import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class RecorderReal {
  final _rec = Record();
  String? _path;

  Future<bool> hasPermission() => _rec.hasPermission();

  Future<String> start() async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/fluentia_record.wav';
    _path = path;
    await _rec.start(
      path: path,
      encoder: AudioEncoder.wav,
      bitRate: 128000,
      samplingRate: 16000,
    );
    return path;
  }

  Future<File?> stop() async {
    final stopped = await _rec.stop();
    final actual = stopped ?? _path;
    if (actual == null) return null;
    return File(actual);
  }
}

*/
