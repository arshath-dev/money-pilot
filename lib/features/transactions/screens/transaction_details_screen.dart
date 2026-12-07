import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/safe_first.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/providers.dart';

import '../../dashboard/providers/dashboard_provider.dart';
import '../../categories/providers/categories_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../business/providers/projects_provider.dart';
import '../../travel/providers/travel_providers.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../../investments/providers/investments_provider.dart';
import '../../life_areas/providers/life_areas_provider.dart';
import '../../life_areas/utils/life_area_lookup.dart';
import '../../people_money/providers/people_money_provider.dart';
import '../../search/providers/global_search_provider.dart';
import '../../notes/widgets/linked_notes_widget.dart';
import '../providers/transactions_provider.dart';
import '../utils/transaction_mapper.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/models/life_area_model.dart';
import '../../../core/widgets/app_ui.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/spending_nature.dart';

class TransactionDetailsViewModel {
  final TransactionModel transaction;
  final String accountName;
  final String? toAccountName;
  final String? categoryName;
  final String? clientName;
  final String? projectName;
  final String? travelName;
  final String? billName;
  final String? subscriptionName;
  final String? wishlistName;
  final String? investmentName;
  final String? lifeAreaName;

  TransactionDetailsViewModel({
    required this.transaction,
    required this.accountName,
    this.toAccountName,
    this.categoryName,
    this.clientName,
    this.projectName,
    this.travelName,
    this.billName,
    this.subscriptionName,
    this.wishlistName,
    this.investmentName,
    this.lifeAreaName,
  });
}

final transactionDetailsProvider = FutureProvider.family<TransactionDetailsViewModel, String>((ref, transactionId) async {
  final transactions = await ref.watch(transactionsProvider.future);
  final transaction = transactions.firstWhere((t) => t.id == transactionId, orElse: () => throw Exception('Transaction not found'));

  final accounts = await ref.watch(accountsProvider.future).catchError((_) => <AccountModel>[]);
  final account = safeFirstWhere(accounts, (a) => a.id == transaction.accountId);
  final toAccount = transaction.toAccountId != null ? safeFirstWhere(accounts, (a) => a.id == transaction.toAccountId) : null;
  
  final categories = await ref.watch(categoriesProvider.future).catchError((_) => <CategoryModel>[]);
  final category = safeFirstWhere(categories, (c) => c.id == transaction.categoryId);

  String? clientName;
  if (transaction.linkedClientId != null) {
    final clients = await ref.watch(clientsProvider.future).catchError((_) => <ClientModel>[]);
    clientName = safeFirstWhere(clients, (c) => c.id == transaction.linkedClientId)?.name;
  }

  String? projectName;
  if (transaction.linkedProjectId != null) {
    final projects = await ref.watch(projectsProvider.future).catchError((_) => <ProjectModel>[]);
    projectName = safeFirstWhere(projects, (p) => p.id == transaction.linkedProjectId)?.title;
  }

  String? travelName;
  if (transaction.linkedTravelId != null) {
    final travels = await ref.watch(travelsStreamProvider.future).catchError((_) => <TravelModel>[]);
    travelName = safeFirstWhere(travels, (t) => t.id == transaction.linkedTravelId)?.destination;
  }

  String? billName;
  if (transaction.linkedBillId != null) {
    final bills = await ref.watch(billsProvider.future).catchError((_) => <BillModel>[]);
    billName = safeFirstWhere(bills, (b) => b.id == transaction.linkedBillId)?.name;
  }

  String? subscriptionName;
  if (transaction.linkedSubscriptionId != null) {
    final subs = await ref.watch(subscriptionsProvider.future).catchError((_) => <SubscriptionModel>[]);
    subscriptionName = safeFirstWhere(subs, (s) => s.id == transaction.linkedSubscriptionId)?.name;
  }

  String? wishlistName;
  if (transaction.linkedWishlistId != null) {
    final wishlist = await ref.watch(wishlistProvider.future).catchError((_) => <WishlistModel>[]);
    wishlistName = safeFirstWhere(wishlist, (w) => w.id == transaction.linkedWishlistId)?.itemName;
  }

  String? investmentName;
  if (transaction.linkedInvestmentId != null) {
    final invs = await ref.watch(investmentsProvider.future).catchError((_) => <InvestmentModel>[]);
    investmentName = safeFirstWhere(invs, (i) => i.id == transaction.linkedInvestmentId)?.name;
  }

  String? lifeAreaName;
  if (transaction.lifeArea != null) {
    final areas = await ref.watch(lifeAreasProvider.future).catchError((_) => <LifeAreaModel>[]);
    lifeAreaName = findLifeArea(areas, transaction.lifeArea)?.name;
  }

  return TransactionDetailsViewModel(
    transaction: transaction,
    accountName: account?.name ?? 'Unknown Account',
    toAccountName: toAccount?.name,
    categoryName: category?.name,
    clientName: clientName,
    projectName: projectName,
    travelName: travelName,
    billName: billName,
    subscriptionName: subscriptionName,
    wishlistName: wishlistName,
    investmentName: investmentName,
    lifeAreaName: lifeAreaName,
  );
});

class TransactionDetailsScreen extends ConsumerWidget {
  final String transactionId;

  const TransactionDetailsScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(transactionDetailsProvider(transactionId));

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Transaction'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: Icon(FluentIcons.edit_24_regular, color: context.appColors.primaryDark),
            onPressed: () => context.push('/transactions/edit/$transactionId'),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: Icon(FluentIcons.delete_24_regular, color: context.appColors.expense),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: asyncData.when(
        skipLoadingOnReload: true,
        data: (data) => _buildContent(context, data),
        loading: () => const Padding(padding: EdgeInsets.all(24), child: SkeletonList(rows: 5)),
        error: (err, stack) => Center(child: Text('Error: $err', style: TextStyle(color: context.appColors.expense))),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('Are you sure you want to delete this transaction? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(transactionRepositoryProvider).deleteTransactionWithBalanceUpdate(transactionId);
                ref.invalidate(transactionsProvider);
                ref.invalidate(peopleLedgerProvider);
                ref.invalidate(peopleMoneySummaryProvider);
                ref.invalidate(recentTransactionsProvider);
                ref.invalidate(currentMonthSummaryProvider);
                ref.invalidate(globalSearchProvider);
                ref.invalidate(accountsProvider);
                ref.invalidate(totalBalanceProvider);
                
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Transaction deleted')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to delete transaction')),
                  );
                }
              }
            },
            style: FilledButton.styleFrom(backgroundColor: context.appColors.expense),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, TransactionDetailsViewModel data) {
    final t = data.transaction;
    
    final bool isIncome = t.type == 'income';
    final bool isTransfer = t.type == 'transfer';
    final String prefix = isIncome ? '+' : (isTransfer ? '' : '-');
    final String? foreign = foreignCurrencyOf(t);
    final Color amountColor = isTransfer 
        ? context.appColors.transfer 
        : (isIncome ? context.appColors.income : context.appColors.expense);
    

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              children: [
                IconTile(
                  icon: isTransfer
                      ? FluentIcons.arrow_swap_24_regular
                      : (isIncome ? FluentIcons.arrow_down_left_24_regular : FluentIcons.arrow_up_right_24_regular),
                  color: amountColor,
                  size: 68,
                  iconSize: 32,
                ),
                const SizedBox(height: 16),
                Text(
                  t.title != null && t.title!.trim().isNotEmpty 
                      ? t.title! 
                      : TransactionMapper.mapMoneyActionLabel(t.moneyAction),
                  style: TextStyle(color: context.appColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                MoneyText(
                  foreign == null ? t.amount : t.originalAmount!,
                  sign: prefix,
                  currencyCode: foreign,
                  tone: isIncome || isTransfer ? MoneyTone.income : MoneyTone.expense,
                  style: TextStyle(color: amountColor, fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
                // Entered in another currency: what it comes to in the app's
                // currency, and the rate used.
                if (foreign != null && !CurrencyFormatter.isPrivacyModeEnabled) ...[
                  const SizedBox(height: 4),
                  Text(
                    '≈ ${CurrencyFormatter.format(t.amount)}'
                    '${t.originalAmount! != 0 ? ' · 1 $foreign = ${formatRate(t.amount / t.originalAmount!)} ${CurrencyFormatter.currencyCode}' : ''}',
                    style: TextStyle(color: context.appColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 8),
                StatusPill(label: TransactionMapper.mapMoneyActionLabel(t.moneyAction), color: amountColor),
                if (originalAmountLabel(t) case final original?) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Entered as $original',
                    style: TextStyle(color: context.appColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),

                Material(
                  color: context.appColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: context.appColors.border)),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _buildRow(context, FluentIcons.tag_24_regular, 'Type', _capitalize(t.type)),
                      _buildDivider(context),
                      _buildRow(context, FluentIcons.apps_list_24_regular, 'Money action', TransactionMapper.mapMoneyActionLabel(t.moneyAction)),
                      _buildDivider(context),
                      _buildRow(context, FluentIcons.calendar_ltr_24_regular, 'Date', DateFormatter.formatTransactionDate(t.date)),
                      if (data.categoryName != null) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.folder_24_regular, 'Category', data.categoryName!),
                      ],
                      _buildDivider(context),
                      _buildRow(context, FluentIcons.wallet_24_regular, 'Account', data.accountName),
                      
                      if (isTransfer) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.arrow_right_24_regular, 'To account', data.toAccountName ?? 'Unknown account'),
                      ],
                      
                      if (data.lifeAreaName != null) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.leaf_one_24_regular, 'Life area', _capitalize(data.lifeAreaName!)),
                      ] else if (t.lifeArea != null && !t.lifeArea!.contains('-')) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.leaf_one_24_regular, 'Life area', _capitalize(t.lifeArea!)),
                      ],
                      if (t.needWantType != null) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.heart_24_regular, 'Need or want', _capitalize(t.needWantType!)),
                      ],
                      if (t.spendingNature != null) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.shopping_bag_24_regular, 'Spending', SpendingNature.labels[normalizeSpendingNature(t.spendingNature)] ?? _capitalize(t.spendingNature!)),
                      ],
                      if (t.note != null && t.note!.trim().isNotEmpty) ...[
                        _buildDivider(context),
                        _buildRow(context, FluentIcons.note_24_regular, 'Note', t.note!),
                      ],
                    ],
                  ),
                ),

                if (_hasLinkedItems(t)) ...[
                  const SizedBox(height: 20),
                  const Align(alignment: Alignment.centerLeft, child: GroupLabel('Linked to')),
                  Material(
                    color: context.appColors.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: context.appColors.border)),
                    clipBehavior: Clip.antiAlias,
                    child: Builder(
                      builder: (context) {
                        List<Widget> rows = [];
                        if (t.linkedBillId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.receipt_24_regular, 'Bill', data.billName));
                        }
                        if (t.linkedSubscriptionId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.arrow_sync_24_regular, 'Subscription', data.subscriptionName));
                        }
                        if (t.linkedClientId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.person_24_regular, 'Client', data.clientName));
                        }
                        if (t.linkedProjectId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.briefcase_24_regular, 'Project', data.projectName));
                        }
                        if (t.linkedTravelId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.airplane_24_regular, 'Travel', data.travelName));
                        }
                        if (t.linkedWishlistId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.star_24_regular, 'Wishlist', data.wishlistName));
                        }
                        if (t.linkedInvestmentId != null) {
                          rows.add(_buildLinkedRow(context, FluentIcons.data_trending_24_regular, 'Investment', data.investmentName));
                        }

                        List<Widget> children = [];
                        for (int i = 0; i < rows.length; i++) {
                          children.add(rows[i]);
                          if (i < rows.length - 1) {
                            children.add(_buildDivider(context));
                          }
                        }

                        return Column(children: children);
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                LinkedNotesWidget(
                  linkedTransactionId: t.id,
                  prefilledType: 'finance',
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _hasLinkedItems(TransactionModel t) {
    return t.linkedBillId != null ||
           t.linkedSubscriptionId != null ||
           t.linkedClientId != null ||
           t.linkedProjectId != null ||
           t.linkedTravelId != null ||
           t.linkedWishlistId != null ||
           t.linkedInvestmentId != null;
  }

  Widget _buildRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconTile(icon: icon, color: context.appColors.primary, size: 36, iconSize: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: TextStyle(color: context.appColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(color: context.appColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedRow(BuildContext context, IconData icon, String label, String? value) {
    final String displayValue = value ?? 'Linked item unavailable';
    return _buildRow(context, icon, label, displayValue);
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(color: context.appColors.divider, height: 1, thickness: 1, indent: 64);
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).replaceAll('_', ' ');
  }
}
