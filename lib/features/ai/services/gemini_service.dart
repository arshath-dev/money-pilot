import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeminiConnectionException implements Exception {
  final String message;
  GeminiConnectionException(this.message);
  @override
  String toString() => message;
}

class GeminiService {
  Future<String> testConnection(String apiKey, String modelId) async {
    if (apiKey.isEmpty) {
      throw GeminiConnectionException('API key is empty.');
    }

    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=$apiKey');
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": "Reply with only: MoneyPilot connection successful"
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        try {
          final text = data['candidates'][0]['content']['parts'][0]['text'];
          if (text != null && text.toString().isNotEmpty) {
            return text.toString().trim();
          }
        } catch (e) {
          throw GeminiConnectionException('Invalid response structure from Gemini API.');
        }
        return 'MoneyPilot connection successful';
      } else if (response.statusCode == 400) {
        throw GeminiConnectionException('Bad request: Please check the model ID ($modelId) or payload.');
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw GeminiConnectionException('The API key was rejected by Gemini. Please check your key and try again.');
      } else if (response.statusCode == 429) {
        throw GeminiConnectionException('Quota exceeded or rate limited. Please try again later.');
      } else {
        throw GeminiConnectionException('Server error: Gemini returned ${response.statusCode}');
      }
    } on http.ClientException {
      throw GeminiConnectionException('Could not reach Gemini. Check your internet connection.');
    } catch (e) {
      if (e is GeminiConnectionException) rethrow;
      throw GeminiConnectionException('An unexpected network error occurred.');
    }
  }

  Future<List<String>> getAvailableModels(String apiKey) async {
    if (apiKey.isEmpty) return ['gemini-2.5-flash'];
    
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final models = data['models'] as List<dynamic>?;
        if (models != null) {
          final List<String> available = [];
          for (var model in models) {
            final supportedMethods = model['supportedGenerationMethods'] as List<dynamic>?;
            if (supportedMethods != null && supportedMethods.contains('generateContent')) {
              final name = model['name'] as String;
              available.add(name.replaceFirst('models/', ''));
            }
          }
          if (available.isNotEmpty) {
            return available;
          }
        }
      }
    } catch (_) {}
    return ['gemini-2.5-flash'];
  }
}

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});
