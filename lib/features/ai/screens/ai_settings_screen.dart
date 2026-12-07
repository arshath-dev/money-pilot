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
  final _customModelController = TextEditingController();
  bool _isTestingConnection = false;
  bool _isLoadingModels = false;
  bool _useCustomModel = false;
  List<GeminiModel> _availableModels = [];
  String? _modelLoadError;
  String? _lastTestResult;
  String? _lastTestModel;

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
    setState(() {
      _isLoadingModels = true;
      _modelLoadError = null;
    });
    try {
      final service = ref.read(geminiServiceProvider);
      final models = await service.getAvailableModels(apiKey);
      if (mounted) {
        setState(() {
          _availableModels = models;
          _modelLoadError = null;
        });
        // If current model is not in the fetched list, auto-select the first available
        final settings = ref.read(aiSettingsProvider).value;
        if (settings != null && !_availableModels.any((m) => m.id == settings.modelId)) {
          ref.read(aiSettingsProvider.notifier).setModelId(_availableModels.first.id);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _availableModels = [];
          _modelLoadError = e is GeminiException ? e.message : 'Could not load models.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingModels = false);
      }
    }
  }

  @override
  void dispose() {
    _keyController.dispose();
    _customModelController.dispose();
    super.dispose();
  }

  Future<void> _testConnection(String apiKey, String modelId) async {
    setState(() => _isTestingConnection = true);
    try {
      final service = ref.read(geminiServiceProvider);
      await service.testConnection(apiKey, modelId);
      if (mounted) {
        setState(() {
          _lastTestResult = 'success';
          _lastTestModel = modelId;
        });
        AppFeedback.success(context, title: 'Connected successfully', message: 'Using model: $modelId');
      }
    } catch (e) {
      if (mounted) {
        final mappedError = AiErrorMapper.toUserMessage(
          statusCode: e is GeminiException ? e.statusCode : null,
          responseBody: e is GeminiException ? e.responseBody : null,
          exception: e,
        );
        setState(() {
          _lastTestResult = 'failed';
          _lastTestModel = modelId;
        });
        AppFeedback.error(context, title: 'Connection Failed', message: mappedError);
      }
    } finally {
      if (mounted) {
        setState(() => _isTestingConnection = false);
      }
    }
  }

  Future<void> _confirmClearSettings() async {
    final colors = context.appColors;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: Text('Clear AI Settings?', style: TextStyle(color: colors.textPrimary)),
        content: Text(
          'This will remove your saved API key, selected model, and AI connection status from this device.',
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: colors.expense, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ref.read(aiSettingsProvider.notifier).clearAll();
        ref.read(aiDiagnosticsProvider.notifier).clear();
        setState(() {
          _availableModels = [];
          _modelLoadError = null;
          _lastTestResult = null;
          _lastTestModel = null;
          _useCustomModel = false;
        });
        if (mounted) {
          AppFeedback.success(context, title: 'AI settings cleared');
        }
      } catch (e) {
        if (mounted) {
          AppFeedback.error(context, title: 'Error', message: 'Could not clear AI settings. Please try again.');
        }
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
        skipLoadingOnReload: true,
        data: (settings) => _buildBody(context, settings, colors),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading settings.', style: TextStyle(color: colors.expense))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AiSettings settings, AppColorsExtension colors) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Enable AI ───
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Enable AI Assistance', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Unlock optional intelligence features', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                    ],
                  ),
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
            
            // ─── Privacy Notice ───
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

            // ─── AI PROVIDER ───
            _buildSectionHeader('AI PROVIDER', colors),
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

            // ─── API KEY ───
            _buildSectionHeader('API KEY', colors),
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
                          Text('API Key saved', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
                          Text(
                            _maskKey(settings.apiKey!),
                            style: TextStyle(color: colors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(aiSettingsProvider.notifier).clearApiKey();
                        setState(() {
                          _availableModels = [];
                          _modelLoadError = null;
                        });
                      },
                      child: Text('Edit Key', style: TextStyle(color: colors.primary)),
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

            // ─── GEMINI MODELS ───
            _buildSectionHeader('GEMINI MODELS', colors),
            const SizedBox(height: 12),
            _buildModelsSection(settings, colors),
            const SizedBox(height: 24),

            // ─── CONTEXT MODE ───
            _buildSectionHeader('CONTEXT MODE', colors),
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
              _buildSectionHeader('FULL DATA TRANSACTION LIMIT', colors),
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

            // ─── CONNECTION TEST ───
            _buildSectionHeader('CONNECTION TEST', colors),
            const SizedBox(height: 12),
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
            if (_lastTestResult != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_lastTestResult == 'success' ? colors.income : colors.expense).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _lastTestResult == 'success' ? Icons.check_circle : Icons.error,
                      color: _lastTestResult == 'success' ? colors.income : colors.expense,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _lastTestResult == 'success' ? 'Connected successfully' : 'Connection failed',
                            style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          if (_lastTestModel != null)
                            Text('Model: $_lastTestModel', style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // ─── DIAGNOSTICS (DEBUG) ───
            if (kDebugMode) ...[
              const SizedBox(height: 32),
              _buildSectionHeader('AI DIAGNOSTICS (DEBUG ONLY)', colors),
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
                        _buildDiagnosticRow('Models Loaded:', _availableModels.length.toString(), colors),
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
            ],

            // ─── DANGER ZONE ───
            const SizedBox(height: 32),
            _buildSectionHeader('DANGER ZONE', colors),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _confirmClearSettings,
              icon: Icon(Icons.delete_forever, color: colors.expense),
              label: Text('Clear All AI Settings', style: TextStyle(color: colors.expense)),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.expense,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                side: BorderSide(color: colors.expense.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ─── Models Section ───
  Widget _buildModelsSection(AiSettings settings, AppColorsExtension colors) {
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
          // Current model + refresh
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Selected Model', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
              if (settings.apiKey != null)
                TextButton.icon(
                  onPressed: _isLoadingModels ? null : () => _fetchModels(settings.apiKey!),
                  icon: _isLoadingModels 
                      ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary))
                      : Icon(Icons.refresh, size: 16, color: colors.primary),
                  label: Text('Refresh', style: TextStyle(color: colors.primary, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Loading state
          if (_isLoadingModels) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
          ],

          // Error state
          if (_modelLoadError != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.expense.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: colors.expense, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _modelLoadError!,
                      style: TextStyle(color: colors.expense, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Model dropdown
          if (!_useCustomModel) ...[
            if (_availableModels.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _availableModels.any((m) => m.id == settings.modelId) ? settings.modelId : _availableModels.first.id,
                    dropdownColor: colors.surface,
                    icon: Icon(Icons.arrow_drop_down, color: colors.textSecondary),
                    isExpanded: true,
                    style: TextStyle(color: colors.textPrimary, fontSize: 14),
                    items: _availableModels.map((model) {
                      return DropdownMenuItem(
                        value: model.id,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(model.displayName, overflow: TextOverflow.ellipsis),
                            Text(model.id, style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref.read(aiSettingsProvider.notifier).setModelId(val);
                      }
                    },
                  ),
                ),
              ),
              if (_availableModels.length == 1) ...[
                const SizedBox(height: 8),
                Text('Only one compatible model found.', style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              ],
            ] else if (!_isLoadingModels && _modelLoadError == null) ...[
              Text(
                settings.modelId,
                style: TextStyle(color: colors.textPrimary, fontSize: 14),
              ),
            ],
          ] else ...[
            // Custom model entry
            TextField(
              controller: _customModelController,
              style: TextStyle(color: colors.textPrimary),
              decoration: InputDecoration(
                hintText: 'e.g. gemini-2.5-flash',
                hintStyle: TextStyle(color: colors.textSecondary),
                filled: true,
                fillColor: colors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: colors.border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: colors.border)),
                suffixIcon: IconButton(
                  icon: Icon(Icons.check, color: colors.primary),
                  onPressed: () {
                    final val = _customModelController.text.trim();
                    if (val.isNotEmpty) {
                      ref.read(aiSettingsProvider.notifier).setModelId(val);
                      _customModelController.clear();
                    }
                  },
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              setState(() {
                _useCustomModel = !_useCustomModel;
                if (_useCustomModel) {
                  _customModelController.text = settings.modelId;
                }
              });
            },
            child: Text(
              _useCustomModel ? '← Use model list' : 'Use custom model ID',
              style: TextStyle(color: colors.primary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Helpers ───
  Widget _buildSectionHeader(String title, AppColorsExtension colors) {
    return Text(title, style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2));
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
