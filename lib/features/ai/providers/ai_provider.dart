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
You are MoneyPilot, a personal finance and business finance assistant.
Use only the provided MoneyPilot context.
Be practical, concise, and action-oriented.
Do not invent transactions.
If data is missing, say what is missing.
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
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
      if (text != null) {
        return text.toString().trim();
      }
      return 'I received a response, but could not parse the text.';
    } else {
      throw Exception('Gemini API Error: ${response.statusCode} - ${response.body}');
    }
  }
}
