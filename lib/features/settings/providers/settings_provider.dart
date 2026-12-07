import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../data/local/app_database.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/currency/currency_rebase_service.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../analytics/providers/analytics_provider.dart';
import '../../bills/providers/bills_provider.dart';
import '../../budgets/providers/budgets_provider.dart';
import '../../investments/providers/investments_provider.dart';
import '../../goals/providers/goals_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../../travel/providers/travel_providers.dart';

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
    
    CurrencyFormatter.isPrivacyModeEnabled = settings.privacyModeEnabled;
    CurrencyFormatter.setCurrency(settings.currencyCode);
    return settings;
  }

  /// Switches the app to [to], converting every saved amount at [rate]
  /// (1 current = [rate] [to]). All or nothing; throws on failure.
  Future<void> changeCurrency({required String to, required double rate}) async {
    final current = state.value;
    if (current == null) return;
    if (current.currencyCode.toUpperCase() == to.toUpperCase()) return;

    await ref.read(currencyRebaseServiceProvider).rebase(
          from: current.currencyCode,
          to: to,
          rate: rate,
        );

    CurrencyFormatter.setCurrency(to);
    state = AsyncData(current.copyWith(currencyCode: to.toUpperCase(), updatedAt: DateTime.now()));
    // Every amount on screen changes symbol: reload them all at once.
    ref.read(dbRevisionProvider.notifier).bump();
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
    
    CurrencyFormatter.isPrivacyModeEnabled = newValue;
    state = AsyncData(current.copyWith(privacyModeEnabled: newValue));
    
    // Invalidate UI providers to reflect the new privacy state
    ref.invalidate(transactionsProvider);
    ref.invalidate(accountsProvider);
    ref.invalidate(totalBalanceProvider);
    ref.invalidate(availableBalanceProvider);
    ref.invalidate(analyticsProvider);
    ref.invalidate(billsProvider);
    ref.invalidate(budgetsProvider);
    ref.invalidate(investmentsProvider);
    ref.invalidate(goalsProvider);
    ref.invalidate(wishlistProvider);
    ref.invalidate(travelsStreamProvider);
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
