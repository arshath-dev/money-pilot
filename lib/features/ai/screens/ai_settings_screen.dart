import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import '../../../core/theme/app_colors_extension.dart';
import 'package:flutter/foundation.dart';
import '../providers/ai_settings_provider.dart';
import '../providers/ai_diagnostics_provider.dart';
import '../services/gemini_service.dart';
import '../services/ai_error_mapper.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _keyController = TextEditingController();
  bool _isTestingConnection = false;
  bool _isLoadingModels = false;
  List<String> _availableModels = ['gemini-2.5-flash'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final settings = ref.read(aiSettingsProvider).value;
      if (settings != null && settings.apiKey != null && settings.apiKey!.isNotEmpty) {
        _fetchModels(settings.apiKey!);
      }
    });
  }

  Future<void> _fetchModels(String apiKey) async {
    setState(() => _isLoadingModels = true);
    try {
      final service = ref.read(geminiServiceProvider);
      final models = await service.getAvailableModels(apiKey);
      if (mounted) {
        setState(() {
          _availableModels = models.isEmpty ? ['gemini-2.5-flash'] : models;
        });
        final settings = ref.read(aiSettingsProvider).value;
        if (settings != null && !_availableModels.contains(settings.modelId)) {
          ref.read(aiSettingsProvider.notifier).setModelId(_availableModels.first);
        }
      }
    } catch (e) {
      // ignore errors, fallback to existing models
    } finally {
      if (mounted) {
        setState(() => _isLoadingModels = false);
      }
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  Future<void> _testConnection(String apiKey, String modelId) async {
    setState(() => _isTestingConnection = true);
    try {
      final service = ref.read(geminiServiceProvider);
      await service.testConnection(apiKey, modelId);
      if (mounted) {
        AppFeedback.success(context, title: 'Gemini connected', message: 'MoneyPilot can reach Gemini using your API key.');
      }
    } catch (e) {
      if (mounted) {
        final mappedError = AiErrorMapper.toUserMessage(
          statusCode: e is GeminiException ? e.statusCode : null,
          responseBody: e is GeminiException ? e.responseBody : null,
          exception: e,
        );
        AppFeedback.error(context, title: 'Connection Failed', message: mappedError);
      }
    } finally {
      if (mounted) {
        setState(() => _isTestingConnection = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(aiSettingsProvider);
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('AI Settings', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: settingsAsync.when(
        data: (settings) => _buildBody(context, settings, colors),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AiSettings settings, AppColorsExtension colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Enable AI
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Enable AI Assistance', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Unlock optional intelligence features', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  ],
                ),
                Switch(
                  value: settings.isEnabled,
                  activeThumbColor: colors.primary,
                  onChanged: (val) {
                    ref.read(aiSettingsProvider.notifier).setEnabled(val);
                  },
                ),
              ],
            ),
          ),
          
          if (settings.isEnabled) ...[
            const SizedBox(height: 24),
            
            // Privacy Notice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'AI is optional. MoneyPilot works fully without AI. When enabled, only anonymized summaries are sent to your selected AI provider. Raw transactions, notes, client names, account names, and IDs are not sent.',
                      style: TextStyle(color: colors.textPrimary, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Provider
            Text('AI PROVIDER', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: settings.provider,
                  dropdownColor: colors.surface,
                  icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
                  isExpanded: true,
                  style: TextStyle(color: colors.textPrimary, fontSize: 16),
                  items: [
                    const DropdownMenuItem(value: 'gemini', child: Text('Google Gemini (Recommended)')),
                    DropdownMenuItem(value: 'openai', child: Text('OpenAI (Coming Soon)', style: TextStyle(color: colors.textSecondary))),
                  ],
                  onChanged: (val) {
                    if (val != null && val == 'gemini') {
                      ref.read(aiSettingsProvider.notifier).setProvider(val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),

            // API Key
            Text('API KEY (STORED SECURELY)', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            if (settings.apiKey != null && settings.apiKey!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: colors.income),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('API Key is configured', style: TextStyle(color: colors.textPrimary)),
                          Text(
                            settings.apiKey != null && settings.apiKey!.length > 4 
                                ? 'AIza...${settings.apiKey!.substring(settings.apiKey!.length - 4)}'
                                : '***',
                            style: TextStyle(color: colors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(aiSettingsProvider.notifier).clearApiKey();
                      },
                      child: Text('Clear', style: TextStyle(color: colors.expense)),
                    ),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _keyController,
                      style: TextStyle(color: colors.textPrimary),
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'Enter your API key',
                        hintStyle: TextStyle(color: colors.textSecondary),
                        filled: true,
                        fillColor: colors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: colors.border)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_keyController.text.trim().isNotEmpty) {
                        final newKey = _keyController.text.trim();
                        ref.read(aiSettingsProvider.notifier).setApiKey(newKey);
                        _keyController.clear();
                        _fetchModels(newKey);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
              
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Model ID', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                if (settings.apiKey != null)
                  TextButton.icon(
                    onPressed: _isLoadingModels ? null : () => _fetchModels(settings.apiKey!),
                    icon: _isLoadingModels 
                        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary))
                        : Icon(Icons.refresh, size: 16, color: colors.primary),
                    label: Text('Refresh', style: TextStyle(color: colors.primary)),
                  )
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _availableModels.contains(settings.modelId) ? settings.modelId : _availableModels.first,
                  dropdownColor: colors.surface,
                  icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
                  isExpanded: true,
                  style: TextStyle(color: colors.textPrimary, fontSize: 16),
                  items: _availableModels.map((model) {
                    return DropdownMenuItem(value: model, child: Text(model));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(aiSettingsProvider.notifier).setModelId(val);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('CONTEXT MODE', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<AiContextMode>(
                  value: settings.mode,
                  dropdownColor: colors.surface,
                  icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
                  isExpanded: true,
                  style: TextStyle(color: colors.textPrimary, fontSize: 16),
                  items: const [
                    DropdownMenuItem(value: AiContextMode.safeSummary, child: Text('Safe Summary')),
                    DropdownMenuItem(value: AiContextMode.fullData, child: Text('Full Data (Recommended)')),
                  ],
                  onChanged: (val) async {
                    if (val != null) {
                      if (val == AiContextMode.fullData && settings.mode != AiContextMode.fullData) {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: colors.surface,
                            title: Text('Enable Full Data Mode?', style: TextStyle(color: colors.textPrimary)),
                            content: Text(
                              'Full Data Mode sends your detailed MoneyPilot data to your selected AI provider using your own API key. This may include transactions, notes, account names, client names, project names, bills, subscriptions, goals, travel, business data, and other app records.',
                              style: TextStyle(color: colors.textSecondary),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text('CANCEL', style: TextStyle(color: colors.textSecondary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: colors.primary, foregroundColor: Colors.white),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('I UNDERSTAND'),
                              ),
                            ],
                          ),
                        );
                        if (confirm != true) return;
                      }
                      ref.read(aiSettingsProvider.notifier).setMode(val);
                    }
                  },
                ),
              ),
            ),
            if (settings.mode == AiContextMode.fullData) ...[
              const SizedBox(height: 24),
              Text('FULL DATA TRANSACTION LIMIT', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: settings.transactionLimit,
                    dropdownColor: colors.surface,
                    icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
                    isExpanded: true,
                    style: TextStyle(color: colors.textPrimary, fontSize: 16),
                    items: const [
                      DropdownMenuItem(value: 100, child: Text('100 Transactions')),
                      DropdownMenuItem(value: 250, child: Text('250 Transactions')),
                      DropdownMenuItem(value: 500, child: Text('500 Transactions (Default)')),
                      DropdownMenuItem(value: 1000, child: Text('1000 Transactions')),
                      DropdownMenuItem(value: 1000000, child: Text('All if possible')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(aiSettingsProvider.notifier).setTransactionLimit(val);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: Text('Include Notes', style: TextStyle(color: colors.textPrimary)),
                subtitle: Text('Send transaction notes to AI', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                value: settings.includeNotes,
                activeTrackColor: colors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  ref.read(aiSettingsProvider.notifier).setIncludeNotes(val);
                },
              ),
              SwitchListTile(
                title: Text('Include Client/Project Details', style: TextStyle(color: colors.textPrimary)),
                subtitle: Text('Send contact info and notes to AI', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                value: settings.includeContactDetails,
                activeTrackColor: colors.primary,
                contentPadding: EdgeInsets.zero,
                onChanged: (val) {
                  ref.read(aiSettingsProvider.notifier).setIncludeContactDetails(val);
                },
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: (settings.apiKey != null && !_isTestingConnection) ? () {
                _testConnection(settings.apiKey!, settings.modelId);
              } : null,
              icon: _isTestingConnection
                  ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary))
                  : const Icon(Icons.electrical_services),
              label: Text(_isTestingConnection ? 'Testing...' : 'Test Connection'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: BorderSide(color: settings.apiKey != null ? colors.primary : colors.border),
              ),
            ),
            
            if (kDebugMode) ...[
              const SizedBox(height: 32),
              Text('AI DIAGNOSTICS (DEBUG ONLY)', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Consumer(
                builder: (context, ref, child) {
                  final diagnostics = ref.watch(aiDiagnosticsProvider);
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildDiagnosticRow('API Key Set:', settings.apiKey != null && settings.apiKey!.isNotEmpty ? 'Yes' : 'No', colors),
                        _buildDiagnosticRow('Masked Key:', settings.apiKey != null && settings.apiKey!.isNotEmpty ? _maskKey(settings.apiKey!) : 'N/A', colors),
                        _buildDiagnosticRow('Selected Model:', settings.modelId, colors),
                        _buildDiagnosticRow('Context Mode:', settings.mode == AiContextMode.fullData ? 'Full Data' : 'Safe Summary', colors),
                        _buildDiagnosticRow('Tx Limit:', settings.transactionLimit.toString(), colors),
                        const Divider(height: 24),
                        _buildDiagnosticRow('Last Request Time:', diagnostics.lastRequestTimestamp?.toIso8601String() ?? 'Never', colors),
                        _buildDiagnosticRow('Last Model Used:', diagnostics.lastModelId ?? 'None', colors),
                        _buildDiagnosticRow('Last Status Code:', diagnostics.lastStatusCode?.toString() ?? 'None', colors),
                        _buildDiagnosticRow('Last Context Size:', diagnostics.lastContextSize != null ? '${diagnostics.lastContextSize} chars' : 'None', colors),
                        if (diagnostics.lastErrorCategory != null)
                          _buildDiagnosticRow('Last Error:', diagnostics.lastErrorCategory!, colors),
                      ],
                    ),
                  );
                },
              ),
            ]
          ],
        ],
      ),
    );
  }

  String _maskKey(String key) {
    if (key.length <= 8) return '****';
    return '${key.substring(0, 4)}...${key.substring(key.length - 4)}';
  }

  Widget _buildDiagnosticRow(String label, String value, AppColorsExtension colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          Flexible(
            child: Text(
              value, 
              style: TextStyle(color: colors.textPrimary, fontSize: 12, fontFamily: 'JetBrainsMono'),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
