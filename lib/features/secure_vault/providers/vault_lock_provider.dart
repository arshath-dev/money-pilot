import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'secure_vault_provider.dart';

final vaultLockProvider = Provider<VaultLockService>((ref) {
  final service = VaultLockService(ref);
  ref.onDispose(service.dispose);
  return service;
});

class VaultLockService extends WidgetsBindingObserver {
  final ProviderRef _ref;
  Timer? _inactivityTimer;
  static const _timeoutDuration = Duration(minutes: 5);

  VaultLockService(this._ref) {
    WidgetsBinding.instance.addObserver(this);
    _resetTimer();
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityTimer?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _lockVault();
    } else if (state == AppLifecycleState.resumed) {
      _resetTimer();
    }
  }

  void _resetTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_timeoutDuration, _lockVault);
  }

  void userInteractionDetected() {
    _resetTimer();
  }

  void _lockVault() {
    _ref.read(secureVaultProvider.notifier).lockVault();
  }
}
