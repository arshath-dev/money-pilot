import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/settings_provider.dart';
import 'pin_screen.dart';

class AppLockSettingsScreen extends ConsumerWidget {
  const AppLockSettingsScreen({super.key});

  void _togglePinLock(BuildContext context, WidgetRef ref, bool isCurrentlyLocked) async {
    if (!isCurrentlyLocked) {
      // Enable PIN lock - show Set PIN screen
      final pin = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (ctx) => PinScreen(
            isSettingPin: true,
            onComplete: (pin) => Navigator.pop(ctx, pin),
          ),
        ),
      );

      if (pin != null) {
        final salt = DateTime.now().millisecondsSinceEpoch.toString();
        final bytes = utf8.encode(pin + salt);
        final hash = sha256.convert(bytes).toString();
        await ref.read(appSettingsProvider.notifier).updatePin(hash, salt);
      }
    } else {
      // Disable PIN lock
      await ref.read(appSettingsProvider.notifier).updatePin(null, null);
    }
  }

  void _changePin(BuildContext context, WidgetRef ref) async {
    final pin = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (ctx) => PinScreen(
            isSettingPin: true,
            onComplete: (pin) => Navigator.pop(ctx, pin),
          ),
        ),
      );

      if (pin != null) {
        final salt = DateTime.now().millisecondsSinceEpoch.toString();
        final bytes = utf8.encode(pin + salt);
        final hash = sha256.convert(bytes).toString();
        await ref.read(appSettingsProvider.notifier).updatePin(hash, salt);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PIN successfully changed'), backgroundColor: Colors.green),
          );
        }
      }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final isPinLocked = settingsAsync.value?.appLockEnabled ?? false;

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('App Lock', style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: context.appColors.background,
        elevation: 0,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.appColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.appColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(FluentIcons.info_20_regular, color: context.appColors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'App Lock protects app access on this device. It does not encrypt the local database.',
                    style: TextStyle(color: context.appColors.textSecondary, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: context.appColors.surfaceLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appColors.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: isPinLocked,
                  onChanged: (_) => _togglePinLock(context, ref, isPinLocked),
                  title: Text('Require PIN', style: TextStyle(color: context.appColors.textPrimary)),
                  subtitle: Text('Ask for PIN when opening the app', style: TextStyle(color: context.appColors.textSecondary)),
                  activeThumbColor: context.appColors.primary,
                ),
                if (isPinLocked) ...[
                  Divider(color: context.appColors.border, height: 1),
                  ListTile(
                    title: Text('Change PIN', style: TextStyle(color: context.appColors.textPrimary)),
                    trailing: Icon(FluentIcons.chevron_right_20_regular, color: context.appColors.textSecondary),
                    onTap: () => _changePin(context, ref),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
