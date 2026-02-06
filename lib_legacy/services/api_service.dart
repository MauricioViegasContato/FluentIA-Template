import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

class ApiService {
  String baseUrl;
  ApiService({String? baseUrl})
    : baseUrl = baseUrl ?? 'http://192.168.1.12:8000'; // default

  /// Try a list of candidate base URLs and pick the first that replies to /health.
  /// This runs with short timeouts so it is safe to call at startup.
  Future<void> autoDetect({List<String>? candidates}) async {
    final cand =
        candidates ??
        [
          'http://10.0.2.2:8000', // Android emulator -> host
          'http://10.0.3.2:8000', // Genymotion
          'http://127.0.0.1:8000',
          'http://localhost:8000',
          'http://192.168.1.13:8000',
          baseUrl,
        ];
    for (final c in cand) {
      if (c == null) continue;
      try {
        final uri = Uri.parse('$c/health');
        final resp = await http.get(uri).timeout(const Duration(seconds: 2));
        if (resp.statusCode == 200) {
          baseUrl = c;
          if (kDebugMode) print('ApiService: selected baseUrl=$baseUrl');
          return;
        }
      } catch (e) {
        if (kDebugMode) print('ApiService: host $c not available: $e');
      }
    }
    if (kDebugMode)
      print('ApiService: no responsive host found, keeping $baseUrl');
  }

  Future<String?> uploadAudio(File file) async {
    final uri = Uri.parse('$baseUrl/stt');
    try {
      final req = http.MultipartRequest('POST', uri);
      req.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          file.path,
          filename: 'record.wav',
        ),
      );
      final streamed = await req.send().timeout(const Duration(seconds: 30));
      final resp = await http.Response.fromStream(streamed);
      if (resp.statusCode == 200) {
        final j = jsonDecode(resp.body);
        return j['text'] as String?;
      } else {
        if (kDebugMode)
          print('uploadAudio failed: ${resp.statusCode} ${resp.body}');
        return null;
      }
    } catch (e) {
      if (kDebugMode) print('uploadAudio exception: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> chat(String text) async {
    final uri = Uri.parse('$baseUrl/chat');
    try {
      final resp = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode == 200)
        return jsonDecode(resp.body) as Map<String, dynamic>;
      if (kDebugMode) print('chat failed: ${resp.statusCode} ${resp.body}');
      return null;
    } catch (e) {
      if (kDebugMode) print('chat exception: $e');
      return null;
    }
  }

  Future<Uint8List?> ttsBytes(String text) async {
    final uri = Uri.parse('$baseUrl/tts');
    try {
      final resp = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'text': text}),
          )
          .timeout(const Duration(seconds: 30));
      if (resp.statusCode == 200) return resp.bodyBytes;
      if (kDebugMode) print('tts failed: ${resp.statusCode}');
      return null;
    } catch (e) {
      if (kDebugMode) print('tts exception: $e');
      return null;
    }
  }
}
