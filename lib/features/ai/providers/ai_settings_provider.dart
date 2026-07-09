import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// We use secure storage for all AI settings.

enum AiContextMode { safeSummary, fullData }

class AiSettings {
  final bool isEnabled;
  final String provider;
  final String? apiKey;
  final String modelId;
  final AiContextMode mode;
  final int transactionLimit;
  final bool includeNotes;
  final bool includeContactDetails;

  AiSettings({
    required this.isEnabled,
    required this.provider,
    this.apiKey,
    this.modelId = 'gemini-2.5-flash',
    this.mode = AiContextMode.fullData,
    this.transactionLimit = 500,
    this.includeNotes = true,
    this.includeContactDetails = true,
  });

  AiSettings copyWith({
    bool? isEnabled, 
    String? provider, 
    String? apiKey, 
    String? modelId,
    AiContextMode? mode,
    int? transactionLimit,
    bool? includeNotes,
    bool? includeContactDetails,
  }) {
    return AiSettings(
      isEnabled: isEnabled ?? this.isEnabled,
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      modelId: modelId ?? this.modelId,
      mode: mode ?? this.mode,
      transactionLimit: transactionLimit ?? this.transactionLimit,
      includeNotes: includeNotes ?? this.includeNotes,
      includeContactDetails: includeContactDetails ?? this.includeContactDetails,
    );
  }
}

class AiSettingsNotifier extends StateNotifier<AsyncValue<AiSettings>> {
  final _storage = const FlutterSecureStorage();
  
  AiSettingsNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final isEnabledStr = await _storage.read(key: 'ai_is_enabled');
      final providerStr = await _storage.read(key: 'ai_provider');
      final apiKey = await _storage.read(key: 'ai_api_key');
      final modelIdStr = await _storage.read(key: 'ai_model_id');
      final modeStr = await _storage.read(key: 'ai_context_mode');
      final limitStr = await _storage.read(key: 'ai_tx_limit');
      final incNotesStr = await _storage.read(key: 'ai_inc_notes');
      final incContactStr = await _storage.read(key: 'ai_inc_contact');

      state = AsyncValue.data(AiSettings(
        isEnabled: isEnabledStr == 'true',
        provider: providerStr ?? 'gemini',
        apiKey: apiKey,
        modelId: modelIdStr ?? 'gemini-2.5-flash',
        mode: modeStr == 'safeSummary' ? AiContextMode.safeSummary : AiContextMode.fullData,
        transactionLimit: limitStr != null ? int.tryParse(limitStr) ?? 500 : 500,
        includeNotes: incNotesStr == null ? true : incNotesStr == 'true',
        includeContactDetails: incContactStr == null ? true : incContactStr == 'true',
      ));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await _storage.write(key: 'ai_is_enabled', value: enabled.toString());
    state = state.whenData((s) => s.copyWith(isEnabled: enabled));
  }

  Future<void> setProvider(String provider) async {
    await _storage.write(key: 'ai_provider', value: provider);
    state = state.whenData((s) => s.copyWith(provider: provider));
  }

  Future<void> setApiKey(String key) async {
    await _storage.write(key: 'ai_api_key', value: key);
    state = state.whenData((s) => s.copyWith(apiKey: key));
  }
  
  Future<void> setModelId(String modelId) async {
    await _storage.write(key: 'ai_model_id', value: modelId);
    state = state.whenData((s) => s.copyWith(modelId: modelId));
  }

  Future<void> setMode(AiContextMode mode) async {
    await _storage.write(key: 'ai_context_mode', value: mode.name);
    state = state.whenData((s) => s.copyWith(mode: mode));
  }

  Future<void> setTransactionLimit(int limit) async {
    await _storage.write(key: 'ai_tx_limit', value: limit.toString());
    state = state.whenData((s) => s.copyWith(transactionLimit: limit));
  }

  Future<void> setIncludeNotes(bool include) async {
    await _storage.write(key: 'ai_inc_notes', value: include.toString());
    state = state.whenData((s) => s.copyWith(includeNotes: include));
  }

  Future<void> setIncludeContactDetails(bool include) async {
    await _storage.write(key: 'ai_inc_contact', value: include.toString());
    state = state.whenData((s) => s.copyWith(includeContactDetails: include));
  }

  Future<void> clearApiKey() async {
    await _storage.delete(key: 'ai_api_key');
    state = state.whenData((s) {
      return s.copyWith(apiKey: null);
    });
  }

  Future<void> clearAll() async {
    await _storage.delete(key: 'ai_api_key');
    await _storage.delete(key: 'ai_model_id');
    await _storage.delete(key: 'ai_is_enabled');
    await _storage.delete(key: 'ai_provider');
    await _storage.delete(key: 'ai_context_mode');
    await _storage.delete(key: 'ai_tx_limit');
    await _storage.delete(key: 'ai_inc_notes');
    await _storage.delete(key: 'ai_inc_contact');
    state = AsyncValue.data(AiSettings(
      isEnabled: false,
      provider: 'gemini',
      apiKey: null,
      modelId: 'gemini-2.5-flash',
    ));
  }
}

final aiSettingsProvider = StateNotifierProvider<AiSettingsNotifier, AsyncValue<AiSettings>>((ref) {
  return AiSettingsNotifier();
});
