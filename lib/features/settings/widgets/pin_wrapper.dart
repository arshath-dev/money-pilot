import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';
import '../screens/pin_screen.dart';

class PinWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const PinWrapper({super.key, required this.child});

  @override
  ConsumerState<PinWrapper> createState() => _PinWrapperState();
}

class _PinWrapperState extends ConsumerState<PinWrapper> with WidgetsBindingObserver {
  bool _isLocked = true;
  DateTime? _pausedTime;
  bool? _wasLockEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _pausedTime ??= DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final diff = DateTime.now().difference(_pausedTime!);
        // Lock if backgrounded for more than 1 minute
        if (diff.inMinutes >= 1) {
          setState(() {
            _isLocked = true;
          });
        }
        _pausedTime = null;
      }
    }
  }

  void _verifyPin(String enteredPin, String storedHash, String storedSalt) {
    // Basic verification logic matching setting PIN logic.
    // In production, PBKDF2 or similar is preferred.
    final bytes = utf8.encode(enteredPin + storedSalt);
    final hash = sha256.convert(bytes).toString();

    if (hash == storedHash) {
      setState(() {
        _isLocked = false;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    
    return settingsAsync.when(
      skipLoadingOnReload: true,
      data: (settings) {
        if (_wasLockEnabled == false && settings.appLockEnabled == true) {
          // The user just turned on the lock in the settings.
          // Don't lock them out immediately.
          _isLocked = false;
        }
        _wasLockEnabled = settings.appLockEnabled;

        if (!settings.appLockEnabled || !_isLocked) {
          return widget.child;
        }

        final storedHash = settings.pinHash;
        final storedSalt = settings.pinSalt;

        if (storedHash == null || storedSalt == null) {
          // Fallback if enabled but no PIN exists
          return widget.child;
        }

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ref.watch(themeModeProvider),
          home: PinScreen(
            isSettingPin: false,
            onComplete: (pin) => _verifyPin(pin, storedHash, storedSalt),
          ),
        );
      },
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ref.watch(themeModeProvider),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (_, __) => widget.child,
    );
  }
}
