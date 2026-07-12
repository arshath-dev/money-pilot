import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../transactions/services/smart_transaction_suggestion_service.dart';
import '../../transactions/models/parsed_transaction_draft.dart';
import '../../transactions/widgets/smart_add_confirmation_dialog.dart';
import '../../transactions/services/transaction_save_service.dart';
import 'package:permission_handler/permission_handler.dart';

enum VoiceAddState {
  idle,
  permissionNeeded,
  permissionDenied,
  permissionPermanentlyDenied,
  speechUnavailable,
  listening,
  processingSpeech,
  parsing,
  needsConfirmation,
  saving,
  saved,
  error
}

class VoiceTransactionDialog extends ConsumerStatefulWidget {
  const VoiceTransactionDialog({super.key});

  @override
  ConsumerState<VoiceTransactionDialog> createState() => _VoiceTransactionDialogState();
}

class _VoiceTransactionDialogState extends ConsumerState<VoiceTransactionDialog> {
  late stt.SpeechToText _speech;
  VoiceAddState _state = VoiceAddState.idle;
  String _transcript = '';
  String _errorMessage = '';
  ParsedTransactionDraft? _draft;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _checkPermissionAndInit() async {
    final status = await Permission.microphone.status;
    if (status.isDenied) {
      final newStatus = await Permission.microphone.request();
      if (newStatus.isDenied) {
        setState(() {
          _state = VoiceAddState.permissionDenied;
          _errorMessage = 'Microphone permission was denied. Allow it to use Voice Add.';
        });
        return;
      } else if (newStatus.isPermanentlyDenied) {
        setState(() {
          _state = VoiceAddState.permissionPermanentlyDenied;
          _errorMessage = 'Microphone permission is blocked. Open App Settings and allow Microphone.';
        });
        return;
      }
    } else if (status.isPermanentlyDenied) {
      setState(() {
        _state = VoiceAddState.permissionPermanentlyDenied;
        _errorMessage = 'Microphone permission is blocked. Open App Settings and allow Microphone.';
      });
      return;
    } else if (status.isRestricted) {
      setState(() {
        _state = VoiceAddState.permissionDenied;
        _errorMessage = 'Microphone permission is restricted on this device.';
      });
      return;
    }

    bool available = await _speech.initialize(
      onStatus: (sttStatus) {
        if (sttStatus == 'done') {
          if (_state == VoiceAddState.listening) {
            _stopListening();
          }
        }
      },
      onError: (errorNotification) {
        if (mounted) {
          setState(() {
            _state = VoiceAddState.error;
            _errorMessage = 'I could not hear anything. Try again.';
          });
        }
      },
    );

    if (available && mounted) {
      _startListening();
    } else {
      if (mounted) {
        setState(() {
          _state = VoiceAddState.speechUnavailable;
          _errorMessage = 'Speech recognition is not available on this device. Try typing the transaction manually.';
        });
      }
    }
  }

  void _startListening() {
    setState(() {
      _state = VoiceAddState.listening;
      _transcript = '';
      _errorMessage = '';
    });
    
    _speech.listen(
      onResult: (result) {
        if (mounted) {
          setState(() {
            _transcript = result.recognizedWords;
            if (result.finalResult) {
              _stopListening();
            }
          });
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        cancelOnError: true,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    if (_transcript.trim().isEmpty) {
      setState(() {
        _state = VoiceAddState.error;
        _errorMessage = 'I could not hear anything. Try again.';
      });
      return;
    }
    
    setState(() => _state = VoiceAddState.parsing);
    
    try {
      final parser = ref.read(smartTransactionSuggestionProvider);
      final draft = await parser.parse(_transcript, useGeminiFallback: true);
      
      if (mounted) {
        setState(() {
          _draft = draft;
          _state = VoiceAddState.needsConfirmation;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = VoiceAddState.error;
          _errorMessage = 'Could not parse transaction details.';
        });
      }
    }
  }

  Future<void> _saveDraft(ParsedTransactionDraft finalDraft) async {
    setState(() => _state = VoiceAddState.saving);
    try {
      final saver = ref.read(transactionSaveServiceProvider);
      await saver.saveDraft(finalDraft);
      
      if (mounted) {
        setState(() => _state = VoiceAddState.saved);
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pop(context, true); // true indicates it was saved
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = VoiceAddState.error;
          _errorMessage = 'Failed to save: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_state == VoiceAddState.needsConfirmation && _draft != null) {
      return SmartAddConfirmationDialog(
        draft: _draft!,
        onSave: _saveDraft,
        onCancel: () {
          Navigator.pop(context);
        },
      );
    }

    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 32,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Voice Add Transaction',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Say a transaction like "Paid 250 for tea from cash"',
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Main visualization area
          SizedBox(
            height: 120,
            child: Center(
              child: _buildStateVisual(colors),
            ),
          ),

          const SizedBox(height: 24),
          
          // Transcript / Status text area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: const BoxConstraints(minHeight: 60),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: _buildStatusText(colors),
          ),
          
          const SizedBox(height: 32),
          
          // Action Buttons
          if (_state == VoiceAddState.listening)
            FilledButton.icon(
              onPressed: _stopListening,
              style: FilledButton.styleFrom(
                backgroundColor: colors.expense,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              icon: const Icon(FluentIcons.stop_24_filled),
              label: const Text('Stop & Parse'),
            )
          else if (_state == VoiceAddState.permissionPermanentlyDenied)
            FilledButton.icon(
              onPressed: () {
                openAppSettings();
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              icon: const Icon(FluentIcons.settings_24_regular),
              label: const Text('Open App Settings'),
            )
          else if (_state != VoiceAddState.needsConfirmation && _state != VoiceAddState.saving && _state != VoiceAddState.saved && _state != VoiceAddState.parsing && _state != VoiceAddState.processingSpeech)
            FilledButton.icon(
              onPressed: _checkPermissionAndInit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              icon: const Icon(FluentIcons.mic_24_filled),
              label: Text(_state == VoiceAddState.idle ? 'Start Listening' : 'Try Again'),
            )
        ],
      ),
    );
  }

  Widget _buildStateVisual(AppColorsExtension colors) {
    switch (_state) {
      case VoiceAddState.listening:
        return Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder(
              tween: Tween(begin: 1.0, end: 1.5),
              duration: const Duration(seconds: 1),
              curve: Curves.easeInOut,
              builder: (context, double val, child) {
                return Transform.scale(
                  scale: val,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                  ),
                );
              },
            ),
            CircleAvatar(
              radius: 40,
              backgroundColor: colors.primary,
              child: const Icon(FluentIcons.mic_24_filled, color: Colors.white, size: 40),
            ),
          ],
        );
      case VoiceAddState.parsing:
      case VoiceAddState.processingSpeech:
      case VoiceAddState.saving:
        return const CircularProgressIndicator();
      case VoiceAddState.error:
      case VoiceAddState.permissionNeeded:
      case VoiceAddState.permissionDenied:
      case VoiceAddState.permissionPermanentlyDenied:
      case VoiceAddState.speechUnavailable:
        return CircleAvatar(
          radius: 40,
          backgroundColor: colors.expense.withValues(alpha: 0.1),
          child: Icon(FluentIcons.error_circle_24_regular, color: colors.expense, size: 40),
        );
      case VoiceAddState.saved:
        return CircleAvatar(
          radius: 40,
          backgroundColor: colors.primary.withValues(alpha: 0.1),
          child: Icon(FluentIcons.checkmark_circle_24_regular, color: colors.primary, size: 40),
        );
      default:
        return CircleAvatar(
          radius: 40,
          backgroundColor: colors.surface,
          child: Icon(FluentIcons.mic_24_regular, color: colors.textSecondary, size: 40),
        );
    }
  }

  Widget _buildStatusText(AppColorsExtension colors) {
    switch (_state) {
      case VoiceAddState.idle:
        return Text('Tap the mic and speak your transaction.', style: TextStyle(color: colors.textSecondary), textAlign: TextAlign.center);
      case VoiceAddState.permissionNeeded:
        return Text('MoneyPilot needs microphone access to listen to your transaction.', style: TextStyle(color: colors.expense), textAlign: TextAlign.center);
      case VoiceAddState.permissionDenied:
        return Text('Microphone permission was denied. Allow it to use Voice Add.', style: TextStyle(color: colors.expense), textAlign: TextAlign.center);
      case VoiceAddState.permissionPermanentlyDenied:
        return Text('Microphone permission is blocked. Open App Settings and allow Microphone.', style: TextStyle(color: colors.expense), textAlign: TextAlign.center);
      case VoiceAddState.speechUnavailable:
        return Text('Speech recognition is not available on this device. Try typing the transaction manually.', style: TextStyle(color: colors.expense), textAlign: TextAlign.center);
      case VoiceAddState.listening:
        return Text(
          _transcript.isEmpty ? 'Listening... speak now.' : _transcript,
          style: TextStyle(
            color: _transcript.isEmpty ? colors.textSecondary : colors.textPrimary,
            fontSize: _transcript.isEmpty ? 14 : 16,
            fontStyle: _transcript.isEmpty ? FontStyle.normal : FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        );
      case VoiceAddState.processingSpeech:
        return Text('Converting speech to text...', style: TextStyle(color: colors.textSecondary), textAlign: TextAlign.center);
      case VoiceAddState.parsing:
        return Text('Understanding your transaction...', style: TextStyle(color: colors.textSecondary), textAlign: TextAlign.center);
      case VoiceAddState.needsConfirmation:
        return Text('Review the detected details before saving.', style: TextStyle(color: colors.textSecondary), textAlign: TextAlign.center);
      case VoiceAddState.saving:
        return Text('Saving transaction...', style: TextStyle(color: colors.textSecondary), textAlign: TextAlign.center);
      case VoiceAddState.saved:
        return Text('Transaction saved successfully.', style: TextStyle(color: colors.primary), textAlign: TextAlign.center);
      case VoiceAddState.error:
        return Text(_errorMessage, style: TextStyle(color: colors.expense), textAlign: TextAlign.center);
    }
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }
}
