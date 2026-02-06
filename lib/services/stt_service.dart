import 'package:speech_to_text/speech_to_text.dart' as stt;

class SttService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isAvailable = false;

  bool get isAvailable => _isAvailable;

  Future<bool> init() async {
    try {
      _isAvailable = await _speech.initialize(
        onStatus: (status) => print('STT Status: $status'),
        onError: (errorNotification) => print('STT Error: $errorNotification'),
      );
      return _isAvailable;
    } catch (e) {
      print("STT Init Error: $e");
      return false;
    }
  }

  Future<void> startListening({
    required Function(String) onResult,
    required Function() onDone,
  }) async {
    if (!_isAvailable) await init();

    if (_isAvailable) {
      _speech.listen(
        onResult: (val) {
          onResult(val.recognizedWords);
          if (val.finalResult) {
            onDone();
          }
        },
        localeId: "en_US", // Force English for best 'tutor' experience
        listenFor: const Duration(minutes: 5), // Maximize duration
        pauseFor: const Duration(minutes: 5),  // Infinite silence (Manual Stop)
        partialResults: true,
        cancelOnError: false,
        onDevice: false, // Force server-side recognition for better quality/stability
        listenMode: stt.ListenMode.dictation,
      );
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }
}
