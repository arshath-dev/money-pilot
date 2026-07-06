import 'dart:convert';
import 'package:http/http.dart' as http;


abstract class AiProvider {
  Future<String> generateFinancialInsight({
    required String prompt,
    required Map<String, dynamic> anonymizedContext,
    required String apiKey,
    String modelId = 'gemini-2.5-flash',
  });
}

class GeminiAiProvider implements AiProvider {
  @override
  Future<String> generateFinancialInsight({
    required String prompt,
    required Map<String, dynamic> anonymizedContext,
    required String apiKey,
    String modelId = 'gemini-2.5-flash',
  }) async {
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=$apiKey');

    final systemInstruction = '''
You are MoneyPilot AI, a highly capable financial assistant.
You will be provided with an anonymized JSON summary of the user's finances for the current month.
Answer the user's question directly, concisely, and practically based ONLY on the provided context.
Do NOT use markdown code blocks to format your entire response, just use normal text formatting (bolding is fine).
Context: ${jsonEncode(anonymizedContext)}
''';

    final body = jsonEncode({
      "contents": [
        {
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
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final text = data['candidates']?[0]?['content']?[0]?['parts']?[0]?['text'];
      if (text != null) {
        return text.toString();
      }
      return 'I received a response, but could not parse the text.';
    } else {
      throw Exception('Gemini API Error: ${response.statusCode} - ${response.body}');
    }
  }
}
