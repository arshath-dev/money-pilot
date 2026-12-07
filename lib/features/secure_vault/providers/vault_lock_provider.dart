import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_router.dart';
import 'secure_vault_provider.dart';

final vaultLockProvider = Provider<VaultLockService>((ref) {
  final service = VaultLockService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Auto-locks the Secure Vault when the app goes to the background or after
/// [_timeoutDuration] without any user interaction.
class VaultLockService extends WidgetsBindingObserver {
  final Ref _ref;
  Timer? _inactivityTimer;
  static const _timeoutDuration = Duration(minutes: 5);

  /// While > 0, backgrounding the app does not lock the vault. Used while the
  /// app itself opens a system UI (file picker, share sheet) mid-flow.
  int _suspendCount = 0;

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
    // `inactive` also fires for transient overlays (notification shade,
    // permission dialogs, biometric prompt), so only lock once the app is
    // really in the background.
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      if (_suspendCount == 0) _lockVault();
    } else if (state == AppLifecycleState.resumed) {
      _resetTimer();
    }
  }

  void _resetTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_timeoutDuration, _lockVault);
  }

  /// Call on any user interaction to postpone the inactivity lock.
  void userInteractionDetected() {
    _resetTimer();
  }

  /// Runs [action] (e.g. a file picker) without auto-locking the vault when
  /// the system UI it opens pushes the app to the background.
  Future<T> runWithoutAutoLock<T>(Future<T> Function() action) async {
    _suspendCount++;
    try {
      return await action();
    } finally {
      _suspendCount--;
      _resetTimer();
    }
  }

  void _lockVault() {
    final vault = _ref.read(secureVaultProvider);
    if (!vault.isUnlocked) return;
    _ref.read(secureVaultProvider.notifier).lockVault();

    // If the user is on a vault page, send them to the unlock screen instead
    // of leaving a page that can no longer read or save its data.
    try {
      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      if (path.startsWith('/secure-vault') &&
          path != '/secure-vault/unlock' &&
          path != '/secure-vault/setup') {
        appRouter.go('/secure-vault/unlock');
      }
    } catch (_) {
      // Router not ready yet; nothing to redirect.
    }
  }
}
