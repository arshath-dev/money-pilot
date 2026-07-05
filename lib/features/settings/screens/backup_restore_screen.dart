import 'dart:io';
import 'package:finance_manager/core/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../services/data_management_service.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../providers/settings_provider.dart';

class BackupRestoreScreen extends ConsumerStatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  ConsumerState<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends ConsumerState<BackupRestoreScreen> {
  bool _isLoading = false;

  Future<void> _exportBackup() async {
    setState(() => _isLoading = true);
    try {
      final backupService = ref.read(dataManagementProvider);
      final backupPath = await backupService.exportToJson();
      
      if (mounted) {
        if (!mounted) return; // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup saved successfully to:\n$backupPath'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        if (!mounted) return; // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _importBackup() async {
    try {
      setState(() => _isLoading = true);

      final dir = await getApplicationDocumentsDirectory();
      final backupPath = '${dir.path}/moneypilot_backup.json';
      final file = File(backupPath);

      if (!await file.exists()) {
        throw Exception('Backup file not found at $backupPath');
      }

      // Add IMPORT confirmation dialog
      if (!mounted) return;
      final confirmed = await AppConfirmDialog.show(
        context,
        title: 'Confirm Import',
        content: 'Importing will merge and replace existing data.',
        confirmText: 'Proceed',
        cancelText: 'Cancel',
        requiredTypedConfirmation: 'IMPORT',
        isDanger: true,
      );

      if (confirmed != true) {
        setState(() => _isLoading = false);
        return;
      }

      final backupService = ref.read(dataManagementProvider);
      await backupService.importFromJson(backupPath);
      // Invalidate providers so UI refreshes
      ref.invalidate(accountsProvider);
      ref.invalidate(totalBalanceProvider);
      ref.invalidate(availableBalanceProvider);
      ref.invalidate(recentTransactionsProvider);
      ref.invalidate(appSettingsProvider);

      if (mounted) {
        if (!mounted) return;
        AppFeedback.success(context, title: 'Backup imported', message: 'Backup imported successfully! Data merged.');
      }
    } catch (e) {
      if (mounted) {
        if (!mounted) return;
        AppFeedback.error(context, title: 'Import failed', message: e.toString());
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Backup & Restore', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.background,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                Text(
                  'Your finance data is stored exclusively on this device. Regular backups are highly recommended to prevent data loss.',
                  style: TextStyle(color: context.appColors.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 32),
                ListTile(
                  leading: Icon(Icons.download, color: context.appColors.primary),
                  title: Text('Export Backup', style: TextStyle(color: context.appColors.textPrimary)),
                  subtitle: Text('Save a backup file to your device storage', style: TextStyle(color: context.appColors.textSecondary)),
                  tileColor: context.appColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: context.appColors.border)),
                  onTap: _exportBackup,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Icon(Icons.upload, color: context.appColors.primary),
                  title: Text('Import Backup', style: TextStyle(color: context.appColors.textPrimary)),
                  subtitle: Text('Restore your data from a backup file', style: TextStyle(color: context.appColors.textSecondary)),
                  tileColor: context.appColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: context.appColors.border)),
                  onTap: _importBackup,
                ),
              ],
            ),
    );
  }
}
