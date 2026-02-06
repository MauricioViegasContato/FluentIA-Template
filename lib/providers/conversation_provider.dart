import 'package:flutter/material.dart';
import '../services/tts_service.dart';
import '../services/stt_service.dart';
import '../services/ai_service.dart';
import '../services/gamification_service.dart';

enum ConversationState { idle, listening, processing, speaking }

class ConversationProvider extends ChangeNotifier {
  final TtsService _ttsService = TtsService();
  final SttService _sttService = SttService();
  final AiService _aiService = AiService();
  GamificationService? _gamificationService;

  ConversationState _state = ConversationState.idle;
  String _userText = "";
  String _aiText = "Tap the microphone to start talking!";
  String _correction = "";

  String _currentScenario = "cafe"; // Default
  List<String> _sessionCorrections = [];

  ConversationState get state => _state;
  String get userText => _userText;
  String get aiText => _aiText;
  String get correction => _correction;
  List<String> get sessionCorrections => _sessionCorrections;

  ConversationProvider() {
    _init();
  }

  Future<void> _init() async {
    await _ttsService.init();
    await _sttService.init();
  }

  // Update method for ProxyProvider
  void update(GamificationService game) {
    _gamificationService = game;
  }

  void startSession(String scenario) {
    _currentScenario = scenario;
    _sessionCorrections = [];
    _userText = "";
    _aiText = "Tap the mic to start.";
    _correction = "";
    _state = ConversationState.idle;
    notifyListeners();
  }

  Future<void> startListening() async {
    if (_state == ConversationState.speaking) {
      await _ttsService.stop();
    }

    _state = ConversationState.listening;
    _userText = ""; // Clear previous text
    _correction = ""; // Clear previous correction
    notifyListeners();

    await _sttService.startListening(
      onResult: (text) {
        _userText = text;
        notifyListeners();
      },
      onDone: () {
        if (_userText.isNotEmpty) {
          processResponse(_userText);
        } else {
           _state = ConversationState.idle;
           notifyListeners();
        }
      },
    );
  }

  Future<void> stopListening() async {
    await _sttService.stopListening();
    if (_userText.isNotEmpty) {
       processResponse(_userText);
    } else {
      _state = ConversationState.idle;
      notifyListeners();
    }
  }

  // Public method for Text Input
  Future<void> sendText(String text) async {
    _userText = text; // Update state with typed text
    notifyListeners();
    await processResponse(text);
  }

  Future<void> processResponse(String text) async {
    _state = ConversationState.processing;
    notifyListeners();

    try {
      final result = await _aiService.sendMessage(text, _currentScenario);
      _aiText = result['response'] ?? "";
      _correction = result['correction'] ?? "";
      
      if (_correction.isNotEmpty) {
        _sessionCorrections.add("$_userText -> $_correction");
      }

      // Award XP using the injected service
      if (_gamificationService != null) {
        _gamificationService!.addXp(GamificationService.XP_PER_MESSAGE);
      }

      _speakResponse(_aiText);
    } catch (e) {
      _aiText = "Sorry, I had trouble understanding. Please try again.";
      _speakResponse(_aiText);
    }
  }

  Future<void> _speakResponse(String text) async {
    _state = ConversationState.speaking;
    notifyListeners();

    await _ttsService.speak(text);
    
    // Simpler hack for now: wait estimated duration + buffer
    int duration = (text.length / 10).ceil(); // rough estimate
    await Future.delayed(Duration(seconds: duration));
    
    _state = ConversationState.idle;
    notifyListeners();
  }
}
