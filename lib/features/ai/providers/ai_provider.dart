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

  Future<Map<String, dynamic>> parseVoiceCommand({
    required String voiceText,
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
If receivedFromName or paidToName is missing, say "Sender not added in MoneyPilot". Do not invent a sender from notes unless the name is explicitly structured in the provided context.
IMPORTANT RULE: If the user asks for passwords, API keys, secrets, or Secure Vault items (like 'What is my Gmail password?'), you MUST reply EXACTLY with: 'For your security, MoneyPilot cannot access or reveal Secure Vault secrets.' Do not include any other text in the response.
Context: ${jsonEncode(anonymizedContext)}
''';

    return await _geminiService.generateContent(
      prompt: prompt,
      systemInstruction: systemInstruction,
      apiKey: apiKey,
      modelId: modelId,
    );
  }

  @override
  Future<Map<String, dynamic>> parseVoiceCommand({
    required String voiceText,
    required String apiKey,
    String modelId = 'gemini-2.5-flash',
  }) async {
    const systemInstruction = '''
You are MoneyPilot's smart voice parsing AI. 
Extract transaction details from the given text. 
Return ONLY valid JSON. Do not include markdown blocks or any other text.
Fields to return:
- title (string)
- amount (number)
- type (string: 'income' or 'expense' or 'transfer')
- categoryName (string, optional)
- accountName (string, optional)
- note (string, optional)
''';

    final result = await _geminiService.generateContent(
      prompt: voiceText,
      systemInstruction: systemInstruction,
      apiKey: apiKey,
      modelId: modelId,
    );

    try {
      final text = result.replaceAll('```json', '').replaceAll('```', '').trim();
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }
}

final aiProviderProvider = Provider<AiProvider>((ref) {
  final geminiService = ref.watch(geminiServiceProvider);
  return GeminiAiProvider(geminiService);
});
