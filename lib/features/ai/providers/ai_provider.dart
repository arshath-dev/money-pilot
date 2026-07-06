import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/gemini_service.dart';

abstract class AiProvider {
  Future<String> generateFinancialInsight({
    required String prompt,
    required Map<String, dynamic> anonymizedContext,
    required String apiKey,
    String modelId = 'gemini-2.5-flash',
  });
}

class GeminiAiProvider implements AiProvider {
  final GeminiService _geminiService;

  GeminiAiProvider(this._geminiService);

  @override
  Future<String> generateFinancialInsight({
    required String prompt,
    required Map<String, dynamic> anonymizedContext,
    required String apiKey,
    String modelId = 'gemini-2.5-flash',
  }) async {
    final systemInstruction = '''
You are MoneyPilot, a personal finance and business finance assistant.
Use only the provided MoneyPilot context.
Be practical, concise, and action-oriented.
Do not invent transactions.
If data is missing, say what is missing.
Context: ${jsonEncode(anonymizedContext)}
''';

    return await _geminiService.generateContent(
      prompt: prompt,
      systemInstruction: systemInstruction,
      apiKey: apiKey,
      modelId: modelId,
    );
  }
}

final aiProviderProvider = Provider<AiProvider>((ref) {
  final geminiService = ref.watch(geminiServiceProvider);
  return GeminiAiProvider(geminiService);
});
