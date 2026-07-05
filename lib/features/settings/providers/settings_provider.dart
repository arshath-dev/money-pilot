import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/providers.dart';

final appSettingsProvider = AsyncNotifierProvider<AppSettingsNotifier, AppSettingsTableData>(() {
  return AppSettingsNotifier();
});

class AppSettingsNotifier extends AsyncNotifier<AppSettingsTableData> {
  static const String _defaultId = 'default_settings';

  @override
  Future<AppSettingsTableData> build() async {
    final db = ref.watch(databaseProvider);
    var settings = await (db.select(db.appSettingsTable)..where((s) => s.id.equals(_defaultId))).getSingleOrNull();
    
    if (settings == null) {
      await db.into(db.appSettingsTable).insert(
        const AppSettingsTableCompanion(id: Value(_defaultId)),
      );
      settings = await (db.select(db.appSettingsTable)..where((s) => s.id.equals(_defaultId))).getSingle();
    }
    
    return settings;
  }

  Future<void> togglePrivacyMode() async {
    final current = state.value;
    if (current == null) return;
    
    final db = ref.read(databaseProvider);
    final newValue = !current.privacyModeEnabled;
    
    await db.update(db.appSettingsTable).replace(
      current.copyWith(
        privacyModeEnabled: newValue,
        updatedAt: DateTime.now(),
      ),
    );
    
    state = AsyncData(current.copyWith(privacyModeEnabled: newValue));
  }

  Future<void> updatePin(String? hash, String? salt) async {
    final current = state.value;
    if (current == null) return;
    
    final db = ref.read(databaseProvider);
    final enabled = hash != null && salt != null;
    
    await db.update(db.appSettingsTable).replace(
      current.copyWith(
        appLockEnabled: enabled,
        pinHash: Value(hash),
        pinSalt: Value(salt),
        updatedAt: DateTime.now(),
      ),
    );
    
    final updated = await (db.select(db.appSettingsTable)..where((s) => s.id.equals(_defaultId))).getSingle();
    state = AsyncData(updated);
  }

  Future<void> setThemeMode(String mode) async {
    final current = state.value;
    if (current == null) return;
    
    final db = ref.read(databaseProvider);
    
    await db.update(db.appSettingsTable).replace(
      current.copyWith(
        themeMode: mode,
        updatedAt: DateTime.now(),
      ),
    );
    
    state = AsyncData(current.copyWith(themeMode: mode));
  }
}



/// Convenience provider for Theme Mode
final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  final modeStr = settings?.themeMode ?? 'system';
  switch (modeStr) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
});

/// Convenience provider for Privacy Mode
final privacyModeProvider = Provider<bool>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return settings?.privacyModeEnabled ?? false;
});

/// Convenience provider for App Lock Enabled
final appLockEnabledProvider = Provider<bool>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return settings?.appLockEnabled ?? false;
});

/// Convenience provider for Currency
final currencyProvider = Provider<String>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return settings?.currencyCode ?? 'INR';
});

/// Convenience provider for Default Account
final defaultAccountProvider = Provider<String?>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return settings?.defaultAccountId;
});
