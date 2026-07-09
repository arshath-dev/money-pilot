import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'dart:async';

class GeminiException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseBody;

  GeminiException(this.message, {this.statusCode, this.responseBody});

  @override
  String toString() => message;
}

class GeminiService {
  String _maskKey(String key) {
    if (key.length <= 8) return '****';
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }

  Future<String> generateContent({
    required String prompt,
    required String systemInstruction,
    required String apiKey,
    required String modelId,
  }) async {
    if (apiKey.isEmpty) {
      throw GeminiException('API key is empty.');
    }

    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=$apiKey');
    
    final payload = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "systemInstruction": {
        "parts": [
          {"text": systemInstruction}
        ]
      },
      "generationConfig": {
        "temperature": 0.2,
      }
    };

    final bodyStr = jsonEncode(payload);

    if (kDebugMode) {
      debugPrint('[AI] API key exists: ${apiKey.isNotEmpty} (${_maskKey(apiKey)})');
      debugPrint('[AI] Selected model: $modelId');
      debugPrint('[AI] Context size chars: ${bodyStr.length}');
      debugPrint('[AI] Sending Gemini request...');
    }

    http.Response response;
    try {
      response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: bodyStr,
      ).timeout(const Duration(seconds: 30));
    } on SocketException {
      throw GeminiException('No internet connection.', statusCode: -1);
    } on TimeoutException {
      throw GeminiException('Request timed out.', statusCode: -2);
    } catch (e) {
      throw GeminiException('Network error: $e', statusCode: -3);
    }

    if (kDebugMode) {
      debugPrint('[AI] Gemini status: ${response.statusCode}');
    }

    if (response.statusCode != 200) {
      throw GeminiException(
        'Gemini API error: ${response.statusCode}',
        statusCode: response.statusCode,
        responseBody: response.body,
      );
    }

    // Defensive parsing
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body);
    } catch (e) {
      throw const FormatException('Gemini returned invalid JSON');
    }

    final candidates = json['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw GeminiException('Gemini returned no candidates.', statusCode: 200, responseBody: response.body);
    }

    final content = candidates.first['content'];
    if (content == null) {
      throw GeminiException('Gemini returned empty content block.', statusCode: 200, responseBody: response.body);
    }
    
    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) {
      throw GeminiException('Gemini returned no text parts.', statusCode: 200, responseBody: response.body);
    }

    final text = parts
        .map((p) => p is Map ? p['text'] : null)
        .whereType<String>()
        .join('\n')
        .trim();

    if (text.isEmpty) {
      throw GeminiException('Gemini returned an empty text response.', statusCode: 200, responseBody: response.body);
    }

    return text;
  }

  Future<String> testConnection(String apiKey, String modelId) async {
    try {
      final res = await generateContent(
        prompt: "Reply with only: OK",
        systemInstruction: "You are a connection tester. Reply only with OK.",
        apiKey: apiKey,
        modelId: modelId,
      );
      return res;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<GeminiModel>> getAvailableModels(String apiKey) async {
    if (apiKey.isEmpty) {
      throw GeminiException('API key is empty.', statusCode: -1);
    }
    
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey');
    http.Response response;
    try {
      response = await http.get(url).timeout(const Duration(seconds: 15));
    } on SocketException {
      throw GeminiException('No internet connection.', statusCode: -1);
    } on TimeoutException {
      throw GeminiException('Request timed out.', statusCode: -2);
    } catch (e) {
      throw GeminiException('Network error: $e', statusCode: -3);
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw GeminiException(
        'API key is invalid or unauthorized.',
        statusCode: response.statusCode,
        responseBody: response.body,
      );
    }

    if (response.statusCode != 200) {
      throw GeminiException(
        'Could not fetch models (${response.statusCode}).',
        statusCode: response.statusCode,
        responseBody: response.body,
      );
    }

    final data = jsonDecode(response.body);
    final models = data['models'] as List<dynamic>?;
    if (models == null || models.isEmpty) {
      throw GeminiException('No models returned by the Gemini API.');
    }

    final List<GeminiModel> available = [];
    for (var model in models) {
      final supportedMethods = model['supportedGenerationMethods'] as List<dynamic>?;
      if (supportedMethods != null && supportedMethods.contains('generateContent')) {
        final name = model['name'] as String;
        final displayName = model['displayName'] as String? ?? name;
        final id = name.replaceFirst('models/', '');
        available.add(GeminiModel(id: id, displayName: displayName));
      }
    }

    if (available.isEmpty) {
      throw GeminiException('No compatible models found that support content generation.');
    }

    return available;
  }
}

class GeminiModel {
  final String id;
  final String displayName;

  const GeminiModel({required this.id, required this.displayName});
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

