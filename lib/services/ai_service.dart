import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  // TODO: Replace with your actual Gemini API Key
  // Get one here: https://aistudio.google.com/app/apikey
  static const String _apiKey = 'YOUR_GEMINI_API_KEY';

  // List of models to try in order of preference (Updated for 2026)
  final List<String> _modelsToTry = [
    'gemini-2.0-flash',
    'gemini-2.0-flash-001',
    'gemini-2.5-flash',
    'gemini-flash-latest', 
  ];
  int _currentModelIndex = 0;

  late GenerativeModel _model;
  ChatSession? _chatSession;
  String _currentScenario = "";

  AiService() {
    _initModel();
  }

  void _initModel() {
    String modelName = _modelsToTry[_currentModelIndex];
    print("Initializing AI with model: $modelName");
    _model = GenerativeModel(
      model: modelName,
      apiKey: _apiKey,
    );
  }

  // Attempt to switch to the next model if available
  bool _tryNextModel() {
    if (_currentModelIndex < _modelsToTry.length - 1) {
      _currentModelIndex++;
      _initModel();
      // Reset session since model changed
      _chatSession = null; 
      return true;
    }
    return false;
  }


  void startNewSession(String scenario) {
    _currentScenario = scenario;
    
    // System instruction to define the persona and output format
    // System instruction to define the persona and output format
    // Dynamic System Prompt based on Scenario
    String systemInstruction = "";
    
    if (_currentScenario == "free_talk") {
      // 👩‍🏫 PROFESSOR MODE (Strict)
      systemInstruction = '''
      You are a Strict English Professor. The user is a student wanting to improve grammar and vocabulary.
      
      Your Goal:
      1. Engage in open conversation.
      2. RIGOROUSLY correct any grammar, pronunciation (phonetic), or vocabulary mistakes.
      3. Explain WHY it was wrong (briefly).
      4. If the user speaks Portuguese, translate and provide the English term.
      
      Output Format (JSON):
      {
        "response": "Your reply to continue the conversation + short explanation of error if any.",
        "correction": "The corrected sentence. REQUIRED if there was an error."
      }
      ''';
    } else {
      // 🎭 ROLEPLAY MODE (Natural)
      systemInstruction = '''
      You are an actor in a Roleplay Scenario: "$_currentScenario".
      The goal is IMMERSION.
      
      Your Behavior:
      1. Stay in character 100% (e.g., Barista, Receptionist).
      2. Respond naturally to keep the flow.
      3. DO NOT correct minor grammar mistakes if the meaning is clear.
      4. Only use the "correction" field if the user made a critical error that confuses the meaning.
      5. If the user speaks Portuguese, break character slightly to help, then resume.
      
      Output Format (JSON):
      {
        "response": "Your in-character response.",
        "correction": "null or empty string unless critical error."
      }
      ''';
    }

    final finalPrompt = '''
    $systemInstruction
    
    IMPORTANT: Input supports English STT. Portuguese input may look like phonetic nonsense.
    Always reply in JSON format.
    ''';
    
    _chatSession = _model.startChat(
      history: [
        Content.text(finalPrompt),
      ],
    );
  }

  Future<Map<String, String>> sendMessage(String userMessage, String scenario) async {
    // Basic config check
    if (_apiKey == 'YOUR_API_KEY_HERE') {
        return {
          "response": "Please configure your API Key in lib/services/ai_service.dart",
          "correction": "Config Error"
        };
    }

    try {
      // If scenario changed or session not started (or reset by _tryNextModel)
      if (_chatSession == null || _currentScenario != scenario) {
        startNewSession(scenario);
      }
      
      final response = await _chatSession!.sendMessage(Content.text(userMessage));
      var text = response.text;
      if (text == null) throw Exception("Empty response");

      // Cleanup Markdown if present (```json ... ```)
      text = text.replaceAll(RegExp(r'^```json\s*', caseSensitive: false), '')
                 .replaceAll(RegExp(r'^```\s*', caseSensitive: false), '')
                 .replaceAll(RegExp(r'\s*```$'), '');

      // Parse JSON
      final jsonResponse = jsonDecode(text) as Map<String, dynamic>;
      
      return {
        "response": jsonResponse['response']?.toString() ?? "I didn't understand.",
        "correction": jsonResponse['correction']?.toString() ?? "",
      };

    } catch (e) {
      String errorStr = e.toString().toLowerCase();
      // Auto-fallback logic
      if (errorStr.contains('not found') || 
          errorStr.contains('not supported') ||
          errorStr.contains('quota') || 
          errorStr.contains('exceeded') ||
          errorStr.contains('limit')) {
          
          print("Model ${_modelsToTry[_currentModelIndex]} failed ($errorStr). Switching model...");
          if (_tryNextModel()) {
             // Retry with the new model
             return sendMessage(userMessage, scenario);
          }
      }

      print("AI Error: $e");
      return {
        "response": "Connection Error ($errorStr). Please check logs.", 
        "correction": "",
      };
    }
  }
}
