import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../services/api_service.dart';
import '../services/recorder.dart';

class ChatViewModel extends ChangeNotifier {
  final ApiService api;
  final RecorderService recorder;
  final AudioPlayer _player = AudioPlayer();

  bool isRecording = false;
  bool isProcessing = false;
  String? recognizedText;
  String? replyText;
  String? correction;
  String? replyAudioPath;
  String? recordedFilePath;
  String? errorMessage;

  ChatViewModel({ApiService? apiService, RecorderService? recorderService})
    : api = apiService ?? ApiService(),
      recorder = recorderService ?? RecorderService();

  // Fire-and-forget auto-detect backend host on creation
  void init() {
    api.autoDetect();
  }

  bool get replyAudioExists => replyAudioPath != null;

  Future<void> startRecording() async {
    errorMessage = null;
    final permitted = await recorder.hasPermission();
    if (!permitted) {
      // Try to start anyway to trigger system permission prompt (Record plugin
      // often prompts when start() is called). If it fails, report to UI.
      try {
        await recorder.start();
      } catch (e) {
        errorMessage = 'Microphone permission denied';
        notifyListeners();
        return;
      }
    } else {
      try {
        await recorder.start();
      } catch (e) {
        errorMessage = 'Failed to start recording: $e';
        if (kDebugMode) print(errorMessage);
        notifyListeners();
        return;
      }
      isRecording = true;
      notifyListeners();
    }
  }

  Future<void> stopRecordingAndSend() async {
    isProcessing = true;
    isRecording = false;
    errorMessage = null;
    notifyListeners();

    try {
      final file = await recorder.stop();
      if (file == null) throw Exception('No recording file produced');
      if (kDebugMode) {
        try {
          final len = await file.length();
          print('Recorded file: ${file.path} (size=${len} bytes)');
        } catch (e) {
          print('Could not read recorded file size: $e');
        }
      }

      final stt = await api.uploadAudio(file);
      recognizedText = stt ?? '—';

      // save recorded file path so we can play the original voice later
      recordedFilePath = file.path;

      if (stt != null) {
        final chatResp = await api.chat(stt);
        if (chatResp != null) {
          replyText =
              chatResp['reply'] as String? ?? chatResp['text'] as String?;
          correction = chatResp['correction'] as String?;

          if (replyText != null) {
            final bytes = await api.ttsBytes(replyText!);
            if (bytes != null && bytes.isNotEmpty) {
              if (kDebugMode) print('TTS returned ${bytes.length} bytes');
              final dir = await getTemporaryDirectory();
              final out = File('${dir.path}/fluentia_reply.wav');
              await out.writeAsBytes(bytes, flush: true);
              replyAudioPath = out.path;
              if (kDebugMode) {
                try {
                  final tlen = await out.length();
                  print('Saved TTS file: ${out.path} (size=${tlen} bytes)');
                } catch (e) {
                  print('Could not read TTS file size: $e');
                }
              }
            } else {
              if (kDebugMode) print('TTS returned empty bytes');
            }
          }
        } else {
          errorMessage = 'Chat service returned no response';
        }
      } else {
        errorMessage = 'STT returned no text';
      }
    } catch (e, st) {
      errorMessage = 'Error during audio flow: $e';
      if (kDebugMode) {
        print(errorMessage);
        print(st);
      }
    } finally {
      isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> playReplyAudio() async {
    final toPlay = recordedFilePath ?? replyAudioPath;
    if (toPlay == null) return;
    try {
      await _player.setFilePath(toPlay);
      await _player.play();
    } catch (e) {
      errorMessage = 'playback error: $e';
      if (kDebugMode) print(errorMessage);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
