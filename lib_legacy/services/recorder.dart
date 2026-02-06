import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

// Feature flag: set true to use a real recorder implementation (requires
// adding the `record` plugin in `pubspec.yaml`). Set to true to enable
// real microphone capture. Keep false to use the lightweight mock.
const bool useRealRecorder = true;

class RecorderService {
  final _rec = Record();
  String? _currentPath;

  Future<bool> hasPermission() async {
    if (useRealRecorder) return _rec.hasPermission();
    return true;
  }

  Future<String> start() async {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/fluentia_record.wav';
    _currentPath = path;
    if (useRealRecorder) {
      await _rec.start(
        path: path,
        encoder: AudioEncoder.wav,
        bitRate: 128000,
        samplingRate: 16000,
      );
      return path;
    }

    // Fallback mock: create a short silent WAV placeholder (1s of silence at 16kHz mono)
    final file = File(path);
    final sampleRate = 16000;
    final durationSec = 1;
    final numSamples = sampleRate * durationSec;
    final bytes = _generateSilenceWav(numSamples, sampleRate);
    await file.writeAsBytes(bytes, flush: true);
    return path;
  }

  Future<File?> stop() async {
    if (useRealRecorder) {
      final stopped = await _rec.stop();
      final actual = stopped ?? _currentPath;
      if (actual == null) return null;
      return File(actual);
    }
    if (_currentPath == null) return null;
    return File(_currentPath!);
  }

  Uint8List _generateSilenceWav(int samples, int sampleRate) {
    final bytesPerSample = 2; // 16-bit
    final dataSize = samples * bytesPerSample;
    final header = BytesBuilder();

    void writeString(String s) => header.add(s.codeUnits);
    void writeLEInt(int value, int bytes) {
      final b = Uint8List(bytes);
      for (var i = 0; i < bytes; i++) {
        b[i] = (value >> (8 * i)) & 0xFF;
      }
      header.add(b);
    }

    writeString('RIFF');
    writeLEInt(36 + dataSize, 4);
    writeString('WAVE');
    writeString('fmt ');
    writeLEInt(16, 4); // Subchunk1Size PCM
    writeLEInt(1, 2); // AudioFormat PCM
    writeLEInt(1, 2); // NumChannels
    writeLEInt(sampleRate, 4);
    writeLEInt(sampleRate * bytesPerSample, 4); // ByteRate
    writeLEInt(bytesPerSample, 2); // BlockAlign
    writeLEInt(16, 2); // BitsPerSample
    writeString('data');
    writeLEInt(dataSize, 4);

    final data = Uint8List(dataSize); // silence = zeros
    header.add(data);
    return header.toBytes();
  }
}
