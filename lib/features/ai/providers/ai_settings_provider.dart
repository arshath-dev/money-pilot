import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// We use secure storage for all AI settings.

class AiSettings {
  final bool isEnabled;
  final String provider;
  final String? apiKey;
  final String modelId;

  AiSettings({
    required this.isEnabled,
    required this.provider,
    this.apiKey,
    this.modelId = 'gemini-2.5-flash',
  });

  AiSettings copyWith({bool? isEnabled, String? provider, String? apiKey, String? modelId}) {
    return AiSettings(
      isEnabled: isEnabled ?? this.isEnabled,
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      modelId: modelId ?? this.modelId,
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

      state = AsyncValue.data(AiSettings(
        isEnabled: isEnabledStr == 'true',
        provider: providerStr ?? 'gemini',
        apiKey: apiKey,
        modelId: modelIdStr ?? 'gemini-2.5-flash',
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

  Future<void> clearApiKey() async {
    await _storage.delete(key: 'ai_api_key');
    state = state.whenData((s) {
      return AiSettings(
        isEnabled: s.isEnabled,
        provider: s.provider,
        apiKey: null,
        modelId: s.modelId,
      );
    });
  }
}

final aiSettingsProvider = StateNotifierProvider<AiSettingsNotifier, AsyncValue<AiSettings>>((ref) {
  return AiSettingsNotifier();
});
