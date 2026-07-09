import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../ai/providers/ai_provider.dart';
import '../../ai/providers/ai_settings_provider.dart';

class VoiceTransactionDialog extends ConsumerStatefulWidget {
  const VoiceTransactionDialog({super.key});

  @override
  ConsumerState<VoiceTransactionDialog> createState() => _VoiceTransactionDialogState();
}

class _VoiceTransactionDialogState extends ConsumerState<VoiceTransactionDialog> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _isProcessing = false;
  String _text = '';
  final _fallbackController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    bool available = await _speech.initialize(
      onStatus: (status) => debugPrint('onStatus: $status'),
      onError: (errorNotification) => debugPrint('onError: $errorNotification'),
    );
    if (available && mounted) {
      _startListening();
    }
  }

  void _startListening() {
    setState(() {
      _isListening = true;
      _text = '';
    });
    _speech.listen(
      onResult: (result) {
        setState(() {
          _text = result.recognizedWords;
          if (result.finalResult) {
            _isListening = false;
            _processText(_text);
          }
        });
      },
    );
  }

  void _stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
    if (_text.isNotEmpty) {
      _processText(_text);
    }
  }

  Map<String, dynamic>? _localParse(String text) {
    final lower = text.toLowerCase().trim();
    // "paid 250 for tea" or "spent 250 for food"
    final expRegex = RegExp(r'^(paid|spent)\s+([0-9]+(?:\.[0-9]+)?)\s+(?:for\s+)?(.*)$');
    final expMatch = expRegex.firstMatch(lower);
    if (expMatch != null) {
      return {
        'amount': double.tryParse(expMatch.group(2) ?? '0'),
        'title': expMatch.group(3)?.trim(),
        'type': 'expense'
      };
    }
    
    // "got 100 for work" or "received 500"
    final incRegex = RegExp(r'^(got|received|earned)\s+([0-9]+(?:\.[0-9]+)?)\s+(?:for|from\s+)?(.*)$');
    final incMatch = incRegex.firstMatch(lower);
    if (incMatch != null) {
      return {
        'amount': double.tryParse(incMatch.group(2) ?? '0'),
        'title': incMatch.group(3)?.trim(),
        'type': 'income'
      };
    }
    
    return null;
  }

  Future<void> _processText(String text) async {
    if (text.isEmpty) return;
    
    setState(() {
      _isProcessing = true;
    });

    // 1. Try simple local parsing first
    final localResult = _localParse(text);
    if (localResult != null) {
      if (mounted) {
        Navigator.pop(context, localResult);
      }
      return;
    }

    // 2. Fallback to Gemini AI if local parsing fails
    final settings = ref.read(aiSettingsProvider).value;
    if (settings == null || !settings.isEnabled || settings.apiKey == null || settings.apiKey!.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not understand. AI is disabled or API key is missing for advanced parsing.')));
        Navigator.pop(context);
      }
      return;
    }

    try {
      final ai = ref.read(aiProviderProvider);
      final result = await ai.parseVoiceCommand(voiceText: text, apiKey: settings.apiKey!, modelId: settings.modelId);
      
      if (mounted) {
        Navigator.pop(context, result);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error parsing voice: $e')));
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Smart Add', style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(
              _isProcessing 
                ? 'Analyzing...' 
                : (_isListening ? 'Listening...' : 'Tap mic to speak or type below'),
              style: TextStyle(color: colors.textSecondary),
            ),
            const SizedBox(height: 24),
            if (_isProcessing)
              const CircularProgressIndicator()
            else
              GestureDetector(
                onTap: _isListening ? _stopListening : _startListening,
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: _isListening ? colors.expense.withValues(alpha: 0.1) : colors.primary.withValues(alpha: 0.1),
                  child: Icon(
                    _isListening ? FluentIcons.mic_24_filled : FluentIcons.mic_24_regular,
                    size: 32,
                    color: _isListening ? colors.expense : colors.primary,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            if (_text.isNotEmpty && !_isProcessing)
              Text(_text, style: TextStyle(color: colors.textPrimary, fontSize: 16, fontStyle: FontStyle.italic), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextField(
              controller: _fallbackController,
              decoration: InputDecoration(
                hintText: 'Or type e.g. "Paid 250 for tea"',
                hintStyle: TextStyle(color: colors.textSecondary),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                suffixIcon: IconButton(
                  icon: const Icon(FluentIcons.send_24_regular),
                  onPressed: () {
                    if (_fallbackController.text.isNotEmpty) {
                      _processText(_fallbackController.text);
                    }
                  },
                ),
              ),
              onSubmitted: (val) {
                if (val.isNotEmpty) _processText(val);
              },
            ),
          ],
        ),
      ),
    );
  }
}
