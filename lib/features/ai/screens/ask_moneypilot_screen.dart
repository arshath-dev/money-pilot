import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors_extension.dart';

import '../providers/ai_settings_provider.dart';
import '../providers/ai_context_builder.dart';
import '../providers/ai_provider.dart';

class AskMoneyPilotScreen extends ConsumerStatefulWidget {
  const AskMoneyPilotScreen({super.key});

  @override
  ConsumerState<AskMoneyPilotScreen> createState() => _AskMoneyPilotScreenState();
}

class _AskMoneyPilotScreenState extends ConsumerState<AskMoneyPilotScreen> {
  final _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  late final AiProvider _aiProvider = GeminiAiProvider(); // default to Gemini for now

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final settings = ref.read(aiSettingsProvider).value;
    if (settings == null || !settings.isEnabled || settings.apiKey == null) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });
    _controller.clear();

    try {
      final ctx = await AiContextBuilder.buildContext(ref);
      try {
        final response = await _aiProvider.generateFinancialInsight(
          prompt: text,
          anonymizedContext: ctx,
          apiKey: settings.apiKey!,
          modelId: settings.modelId,
        );
        setState(() {
          _messages.add({'role': 'ai', 'text': response});
          _isLoading = false;
        });
      } catch (innerE) {
        if (innerE.toString().contains('400') && settings.mode == AiContextMode.fullData) {
          // Token limit likely hit, fallback to safeSummary
          setState(() {
            _messages.add({'role': 'error', 'text': 'This request is too large for the AI model. MoneyPilot will summarize older records and retry.'});
          });
          
          // Force Safe Summary mode temporarily for this request
          ref.read(aiSettingsProvider.notifier).setMode(AiContextMode.safeSummary);
          
          final safeCtx = await AiContextBuilder.buildContext(ref);
          final safeResponse = await _aiProvider.generateFinancialInsight(
            prompt: text,
            anonymizedContext: safeCtx,
            apiKey: settings.apiKey!,
            modelId: settings.modelId,
          );
          
          setState(() {
            _messages.add({'role': 'ai', 'text': safeResponse});
            _isLoading = false;
          });
          
          // Revert back to Full Data
          ref.read(aiSettingsProvider.notifier).setMode(AiContextMode.fullData);
        } else {
          rethrow;
        }
      }
    } catch (e, st) {
      print('=== GEMINI ERROR ===');
      print(e);
      print(st);
      print('====================');
      String errorMessage = 'Failed to get response. Please try again.';
      final eStr = e.toString();
      
      if (eStr.contains('Network') || eStr.contains('ClientException') || eStr.contains('Failed host lookup')) {
        errorMessage = 'Could not reach Gemini. Check your internet connection.';
      } else if (eStr.contains('404')) {
        errorMessage = 'Selected Gemini model is not available. Refresh models in AI Settings.';
      } else if (eStr.contains('401') || eStr.contains('403')) {
        errorMessage = 'Invalid or unauthorized API key.';
      } else if (eStr.contains('429')) {
        errorMessage = 'Gemini quota limit reached.';
      } else if (eStr.contains('Exception:')) {
        errorMessage = 'An unexpected error occurred.';
      }

      setState(() {
        _messages.add({'role': 'error', 'text': errorMessage});
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(aiSettingsProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Ask MoneyPilot', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: settingsAsync.when(
        data: (settings) {
          if (!settings.isEnabled || settings.apiKey == null || settings.apiKey!.isEmpty) {
            return _buildSetupPrompt(context, colors);
          }
          return _buildChatInterface(colors);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildSetupPrompt(BuildContext context, AppColorsExtension colors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.psychology, size: 64, color: colors.textSecondary),
            const SizedBox(height: 16),
            Text('AI Assistance is disabled', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Enable it in Settings to ask questions using your own API key. MoneyPilot uses a strict Privacy-First approach where only anonymized summaries are analyzed.',
              style: TextStyle(color: colors.textSecondary, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.push('/settings/ai'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Go to AI Settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatInterface(AppColorsExtension colors) {
    return Column(
      children: [
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome, color: colors.primary.withValues(alpha: 0.5), size: 48),
                      const SizedBox(height: 16),
                      Text('Ask me anything about your finances.', style: TextStyle(color: colors.textSecondary)),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildSuggestionChip('Where can I cut back this month?', colors),
                          _buildSuggestionChip('Will I have money left by month end?', colors),
                          _buildSuggestionChip('Why is my spending high?', colors),
                        ],
                      )
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    final isUser = msg['role'] == 'user';
                    final isError = msg['role'] == 'error';

                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                        decoration: BoxDecoration(
                          color: isUser ? colors.primary : (isError ? colors.expense.withValues(alpha: 0.1) : colors.surface),
                          borderRadius: BorderRadius.circular(16).copyWith(
                            bottomRight: isUser ? const Radius.circular(0) : const Radius.circular(16),
                            bottomLeft: isUser ? const Radius.circular(16) : const Radius.circular(0),
                          ),
                          border: isUser ? null : Border.all(color: isError ? colors.expense : colors.border),
                        ),
                        child: Text(
                          msg['text'] ?? '',
                          style: TextStyle(
                            color: isUser ? Colors.white : (isError ? colors.expense : colors.textPrimary),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (_isLoading)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary)),
                const SizedBox(width: 8),
                Text('MoneyPilot is thinking...', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(16),
          color: colors.surface,
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(color: colors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Ask a question...',
                      hintStyle: TextStyle(color: colors.textSecondary),
                      filled: true,
                      fillColor: colors.background,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: colors.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestionChip(String text, AppColorsExtension colors) {
    return ActionChip(
      label: Text(text, style: TextStyle(color: colors.primary, fontSize: 12)),
      backgroundColor: colors.primary.withValues(alpha: 0.1),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }
}
