import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/currency_formatter.dart';
import 'features/settings/providers/settings_provider.dart';
import 'data/repositories/providers.dart';
import 'features/settings/widgets/pin_wrapper.dart';
import 'features/secure_vault/providers/vault_lock_provider.dart';

class FinanceManagerApp extends ConsumerStatefulWidget {
  const FinanceManagerApp({super.key});

  @override
  ConsumerState<FinanceManagerApp> createState() => _FinanceManagerAppState();
}

class _FinanceManagerAppState extends ConsumerState<FinanceManagerApp> {
  @override
  void initState() {
    super.initState();
    // Trigger seed data on first launch
    Future.microtask(() => ref.read(seedDataStatusProvider));
    
    // Initialize Vault Lock Lifecycle Service
    ref.read(vaultLockProvider);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    // When the saved currency loads (or changes), every amount on screen
    // must be drawn again with the right symbol.
    ref.listen<String>(currencyProvider, (previous, next) {
      if (previous == next) return;
      CurrencyFormatter.setCurrency(next);
      ref.read(dbRevisionProvider.notifier).bump();
    });

    // Any touch postpones the Secure Vault inactivity auto-lock.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => ref.read(vaultLockProvider).userInteractionDetected(),
      child: PinWrapper(
        child: MaterialApp.router(
          title: 'MoneyPilot',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
