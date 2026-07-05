import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../../../core/services/test_data_seeder_service.dart';
import 'package:finance_manager/core/widgets/app_feedback.dart';

class DeveloperToolsScreen extends ConsumerStatefulWidget {
  const DeveloperToolsScreen({super.key});

  @override
  ConsumerState<DeveloperToolsScreen> createState() => _DeveloperToolsScreenState();
}

class _DeveloperToolsScreenState extends ConsumerState<DeveloperToolsScreen> {
  bool _isLoading = false;
  TestSeedSummary? _lastSummary;

  Future<void> _handleAction(String actionName, Future<TestSeedSummary?> Function() action) async {
    setState(() {
      _isLoading = true;
      _lastSummary = null;
    });

    try {
      final summary = await action();
      if (mounted && summary != null) {
        setState(() {
          _lastSummary = summary;
        });
        AppFeedback.info(context, title: 'Info', message: '$actionName completed successfully.');
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, title: 'Action failed', message: e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _confirmDestructiveAction(String expectedWord, String actionDescription) async {
    final result = await AppConfirmDialog.show(
      context,
      title: 'Confirm Action',
      content: 'This will $actionDescription.',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
      requiredTypedConfirmation: expectedWord,
      isDanger: true,
    );

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final seeder = ref.read(testDataSeederServiceProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text('Developer Tools', style: TextStyle(color: colors.textPrimary)),
        backgroundColor: colors.surface,
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.expense.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.expense),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: colors.expense, size: 32),
                        const SizedBox(height: 8),
                        Text(
                          'DEBUG MODE ONLY',
                          style: TextStyle(color: colors.expense, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'These tools mutate the database heavily. They are not available in release builds.',
                          style: TextStyle(color: colors.textSecondary, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildActionCard(
                    title: 'Seed Minimal Test Data',
                    description: 'Clears existing seed data and creates 1 cash account with a starting balance.',
                    icon: Icons.water_drop,
                    onTap: () => _handleAction('Seed Minimal Data', () => seeder.seedMinimalData()),
                    colors: colors,
                  ),

                  _buildActionCard(
                    title: 'Seed Full Test Data',
                    description: 'Clears existing seed data and populates all modules (Accounts, Business, Analytics, etc) to test the UI.',
                    icon: Icons.auto_graph,
                    color: colors.primary,
                    onTap: () => _handleAction('Seed Full Data', () => seeder.seedFullData()),
                    colors: colors,
                  ),

                  _buildActionCard(
                    title: 'Clear Seed Data',
                    description: 'Safely deletes ONLY rows containing the [SEED] tag or seed_ ID. Leaves real user data untouched.',
                    icon: Icons.cleaning_services,
                    color: Colors.orange,
                    onTap: () async {
                      final confirm = await _confirmDestructiveAction('CLEAR', 'delete all seeded records');
                      if (confirm) {
                        await _handleAction('Clear Seed Data', () async {
                          await seeder.clearSeedData();
                          return TestSeedSummary(); // Return empty summary to show success
                        });
                      }
                    },
                    colors: colors,
                  ),

                  _buildActionCard(
                    title: 'Reset + Seed',
                    description: 'Wipes ALL APP DATA entirely (including real user data), then seeds full test data.',
                    icon: Icons.delete_forever,
                    color: colors.expense,
                    onTap: () async {
                      final confirm = await _confirmDestructiveAction('RESET', 'wipe ALL data completely');
                      if (confirm) {
                        await _handleAction('Reset & Seed', () => seeder.resetAndSeedFullData());
                      }
                    },
                    colors: colors,
                  ),

                  if (_lastSummary != null) ...[
                    const SizedBox(height: 32),
                    Text('Seed Summary', style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildSummaryCard(_lastSummary!, colors),
                  ],

                  const SizedBox(height: 32),
                  Text('Smart Add Test Phrases', style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('• Paid 250 for tea from cash\n• Received 5000 from RDS client\n• Transferred 1000 from HDFC to UPI', style: TextStyle(color: colors.textSecondary)),
                ],
              ),
            ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    required AppColorsExtension colors,
    Color? color,
  }) {
    return Card(
      color: colors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: (color ?? colors.textSecondary).withValues(alpha: 0.1),
                child: Icon(icon, color: color ?? colors.textSecondary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(description, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(TestSeedSummary summary, AppColorsExtension colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          _summaryRow('Accounts Created', summary.accountsCreated.toString(), colors),
          _summaryRow('Categories Created', summary.categoriesCreated.toString(), colors),
          _summaryRow('Life Areas Created', summary.lifeAreasCreated.toString(), colors),
          _summaryRow('Transactions Created', summary.transactionsCreated.toString(), colors),
          _summaryRow('Clients Created', summary.clientsCreated.toString(), colors),
          _summaryRow('Projects Created', summary.projectsCreated.toString(), colors),
          const Divider(),
          _summaryRow('Balances Recalculated', summary.balancesRecalculated ? 'Yes' : 'No', colors, isHighlight: true),
          _summaryRow('Data Health', summary.dataHealthStatus, colors, isHighlight: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, AppColorsExtension colors, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: colors.textSecondary)),
          Text(value, style: TextStyle(
            color: isHighlight ? colors.primary : colors.textPrimary,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
          )),
        ],
      ),
    );
  }
}
