import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../../../core/constants/account_type.dart';
import '../../../core/widgets/app_ui.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../../data/models/account_model.dart';
import '../../../core/widgets/money_text.dart';

/// The icon for an account type (bank, cash, card...).
IconData accountTypeIcon(String type) {
  switch (AccountType.normalizeType(type)) {
    case AccountType.bank:
      return FluentIcons.building_bank_24_regular;
    case AccountType.cash:
      return FluentIcons.money_24_regular;
    case AccountType.upi:
      return FluentIcons.phone_24_regular;
    case AccountType.credit:
      return FluentIcons.payment_24_regular;
    case AccountType.savings:
      return FluentIcons.savings_24_regular;
    case AccountType.business:
      return FluentIcons.briefcase_24_regular;
    case AccountType.trading:
      return FluentIcons.data_line_24_regular;
    case AccountType.investment:
      return FluentIcons.arrow_trending_lines_24_regular;
    default:
      return FluentIcons.wallet_24_regular;
  }
}

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final accountsAsync = ref.watch(accountsProvider);
    final totalBalanceAsync = ref.watch(totalBalanceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Accounts'),
        backgroundColor: colors.background,
        actions: [
          IconButton(
            tooltip: 'Add account',
            icon: Icon(FluentIcons.add_24_regular, color: colors.primaryDark),
            onPressed: () => context.push('/accounts/add'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: accountsAsync.when(
        skipLoadingOnReload: true,
        data: (accounts) {
          if (accounts.isEmpty) {
            return Center(
              child: AppEmptyState(
                icon: FluentIcons.wallet_24_regular,
                title: 'No accounts yet',
                message: 'Add your bank, cash or card to start tracking balances.',
                actionLabel: 'Add account',
                onAction: () => context.push('/accounts/add'),
              ),
            );
          }

          final grouped = <String, List<AccountModel>>{};
          for (final acc in accounts) {
            grouped.putIfAbsent(AccountType.normalizeType(acc.type), () => []).add(acc);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark ? const [Color(0xFF177C40), Color(0xFF0D532A)] : [colors.primary, colors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: colors.primary.withValues(alpha: isDark ? 0.15 : 0.28), blurRadius: 24, offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total net worth',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    totalBalanceAsync.when(
                      skipLoadingOnReload: true,
                      data: (val) => MoneyText(
                        val,
                        currencyColor: const Color(0xFFC8F0D6),
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                      ),
                      loading: () => const SizedBox(height: 40),
                      error: (_, __) => const Text('—', style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${accounts.length} ${accounts.length == 1 ? 'account' : 'accounts'}',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              for (final entry in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AccountType.getDisplayName(entry.key),
                          style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      MoneyText(
                        entry.value.fold<double>(0.0, (sum, acc) => sum + acc.currentBalance),
                        style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                AppListGroup(
                  children: [
                    for (final acc in entry.value)
                      AppListRow(
                        leading: IconTile(icon: accountTypeIcon(acc.type), color: Color(acc.color)),
                        title: acc.name,
                        subtitle: acc.remoteId != null ? 'Synced' : null,
                        trailing: MoneyText(
                          acc.currentBalance,
                          style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
                        ),
                        onTap: () => context.push('/accounts/${acc.id}'),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            ],
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 5)),
        error: (err, _) => const Center(child: Text('Could not load accounts')),
      ),
    );
  }
}
