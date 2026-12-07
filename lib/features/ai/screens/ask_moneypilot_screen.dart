import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../core/theme/app_colors_extension.dart';

import 'dart:convert';
import '../providers/ai_settings_provider.dart';
import '../providers/ai_diagnostics_provider.dart';
import '../providers/ai_context_builder.dart';
import '../providers/ai_provider.dart';
import '../services/ai_error_mapper.dart';
import '../services/gemini_service.dart';
import '../widgets/ai_typing_bubble.dart';
import '../widgets/ai_error_bubble.dart';
import '../widgets/ai_action_buttons.dart';

class AskMoneyPilotScreen extends ConsumerStatefulWidget {
  const AskMoneyPilotScreen({super.key});

  @override
  ConsumerState<AskMoneyPilotScreen> createState() => _AskMoneyPilotScreenState();
}

class _AskMoneyPilotScreenState extends ConsumerState<AskMoneyPilotScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (_isLoading) return;
    
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final settings = ref.read(aiSettingsProvider).value;
    if (settings == null || !settings.isEnabled || settings.apiKey == null) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    final aiProvider = ref.read(aiProviderProvider);
    final diagnostics = ref.read(aiDiagnosticsProvider.notifier);

    try {
      Map<String, dynamic> ctx = await AiContextBuilder.buildContext(ref);
      String contextJson = jsonEncode(ctx);
      
      // Context Size Protection
      if (settings.mode == AiContextMode.fullData && contextJson.length > 60000) {
        // Step 1: Reduce transaction limit locally
        ctx = await AiContextBuilder.buildContext(ref, txLimitOverride: 100);
        contextJson = jsonEncode(ctx);
        
        if (contextJson.length > 60000) {
          // Step 2: Fallback to summary
          ctx = await AiContextBuilder.buildContext(ref, modeOverride: AiContextMode.safeSummary);
          contextJson = jsonEncode(ctx);
        }
      }

      try {
        final response = await aiProvider.generateFinancialInsight(
          prompt: text,
          anonymizedContext: ctx,
          apiKey: settings.apiKey!,
          modelId: settings.modelId,
        );
        
        diagnostics.updateDiagnostics(
          statusCode: 200,
          modelId: settings.modelId,
          contextSize: contextJson.length,
          errorCategory: null,
        );

        setState(() {
          _messages.add({'role': 'ai', 'text': response});
          _isLoading = false;
        });
        _scrollToBottom();
      } catch (innerE) {
        if (innerE is GeminiException && innerE.statusCode == 400 && settings.mode == AiContextMode.fullData) {
          setState(() {
            _messages.add({'role': 'error', 'text': 'Your MoneyPilot context is too large for this model. Retrying with a summary...'});
          });
          
          final safeCtx = await AiContextBuilder.buildContext(ref, modeOverride: AiContextMode.safeSummary);
          final safeContextJson = jsonEncode(safeCtx);
          
          final safeResponse = await aiProvider.generateFinancialInsight(
            prompt: text,
            anonymizedContext: safeCtx,
            apiKey: settings.apiKey!,
            modelId: settings.modelId,
          );
          
          diagnostics.updateDiagnostics(
            statusCode: 200,
            modelId: settings.modelId,
            contextSize: safeContextJson.length,
            errorCategory: null,
          );
          
          setState(() {
            _messages.add({'role': 'ai', 'text': safeResponse});
            _isLoading = false;
          });
          _scrollToBottom();
        } else {
          rethrow;
        }
      }
    } catch (e) {
      final statusCode = e is GeminiException ? e.statusCode : null;
      final mappedError = AiErrorMapper.toUserMessage(
        statusCode: statusCode,
        responseBody: e is GeminiException ? e.responseBody : null,
        exception: e,
      );
      
      diagnostics.updateDiagnostics(
        statusCode: statusCode,
        modelId: settings.modelId,
        contextSize: null,
        errorCategory: mappedError,
      );

      setState(() {
        _messages.add({'role': 'error', 'text': mappedError});
        _isLoading = false;
      });
      _scrollToBottom();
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
        skipLoadingOnReload: true,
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
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length + (_isLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length && _isLoading) {
                      return const AiTypingBubble();
                    }
                    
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
                        child: _buildMessageContent(msg, isUser, isError, colors),
                      ),
                    );
                  },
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
                  backgroundColor: _isLoading ? colors.border : colors.primary,
                  child: _isLoading 
                      ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.textSecondary))
                      : IconButton(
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
      onPressed: _isLoading ? null : () {
        _controller.text = text;
        _sendMessage();
      },
    );
  }

  Widget _buildMessageContent(Map<String, String> msg, bool isUser, bool isError, AppColorsExtension colors) {
    if (isError) {
      return AiErrorBubble(
        errorMessage: msg['text'] ?? '',
        onRetry: () {
          // simple retry by sending the last user message
          if (_messages.isNotEmpty && _messages.last['role'] == 'user') {
             _controller.text = _messages.last['text'] ?? '';
             _messages.removeLast(); // remove the error
             _messages.removeLast(); // remove the user msg so it re-adds
             _sendMessage();
          }
        },
        onOpenSettings: () => context.push('/settings/ai'),
      );
    }
    
    if (!isUser) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MarkdownBody(
            data: msg['text'] ?? '',
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(color: colors.textPrimary),
              h1: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              h2: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              h3: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              h4: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              h5: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              h6: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              em: TextStyle(color: colors.textPrimary, fontStyle: FontStyle.italic),
              strong: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold),
              blockquote: TextStyle(color: colors.textSecondary, fontStyle: FontStyle.italic),
              code: TextStyle(color: colors.primary, backgroundColor: colors.background, fontFamily: 'monospace'),
              listBullet: TextStyle(color: colors.textPrimary),
            ),
          ),
          AiActionButtons(text: msg['text'] ?? ''),
        ],
      );
    }

    return Text(
      msg['text'] ?? '',
      style: const TextStyle(color: Colors.white),
    );
  }
}
