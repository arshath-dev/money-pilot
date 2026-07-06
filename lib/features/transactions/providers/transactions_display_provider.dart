import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/safe_first.dart';
import '../../dashboard/providers/dashboard_provider.dart'; // contains accountsProvider
import '../../categories/providers/categories_provider.dart';
import '../../business/providers/clients_provider.dart';
import '../../business/providers/projects_provider.dart';
import '../../travel/providers/travel_providers.dart';
import '../../bills/providers/bills_provider.dart';
import '../../subscriptions/providers/subscriptions_provider.dart';
import '../../wishlist/providers/wishlist_provider.dart';
import '../../investments/providers/investments_provider.dart';
import '../../../data/models/account_model.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/client_model.dart';
import '../../../data/models/project_model.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/models/investment_model.dart';
import '../../../data/models/transaction_model.dart';
import '../models/transaction_display_data.dart';
import '../utils/transaction_mapper.dart';

final transactionsDisplayProvider = FutureProvider.family<List<TransactionDisplayData>, List<TransactionModel>>((ref, transactions) async {
  // We resolve the futures since most of these are FutureProviders or StreamProviders
  final accounts = await ref.watch(accountsProvider.future).catchError((_) => <AccountModel>[]);
  final categories = await ref.watch(categoriesProvider.future).catchError((_) => <CategoryModel>[]);
  final clients = await ref.watch(clientsProvider.future).catchError((_) => <ClientModel>[]);
  final projects = await ref.watch(projectsProvider.future).catchError((_) => <ProjectModel>[]);
  final travels = await ref.watch(travelsStreamProvider.future).catchError((_) => <TravelModel>[]);
  final bills = await ref.watch(billsProvider.future).catchError((_) => <BillModel>[]);
  final subscriptions = await ref.watch(subscriptionsProvider.future).catchError((_) => <SubscriptionModel>[]);
  final wishlists = await ref.watch(wishlistProvider.future).catchError((_) => <WishlistModel>[]);
  final investments = await ref.watch(investmentsProvider.future).catchError((_) => <InvestmentModel>[]);

  return transactions.map((t) {
    final account = safeFirstWhere(accounts, (a) => a.id == t.accountId);
    final toAccount = t.toAccountId != null ? safeFirstWhere(accounts, (a) => a.id == t.toAccountId) : null;
    final category = safeFirstWhere(categories, (c) => c.id == t.categoryId);
    final client = safeFirstWhere(clients, (c) => c.id == t.linkedClientId);
    final project = safeFirstWhere(projects, (p) => p.id == t.linkedProjectId);
    final travel = t.linkedTravelId != null ? safeFirstWhere(travels, (tr) => tr.id == t.linkedTravelId) : null;
    final bill = t.linkedBillId != null ? safeFirstWhere(bills, (b) => b.id == t.linkedBillId) : null;
    final subscription = t.linkedSubscriptionId != null ? safeFirstWhere(subscriptions, (s) => s.id == t.linkedSubscriptionId) : null;
    final String? wId = t.linkedWishlistId;
    final wishlist = wId != null ? safeFirstWhere(wishlists, (w) => w.id == wId) : null;
    final investment = t.linkedInvestmentId != null ? safeFirstWhere(investments, (i) => i.id == t.linkedInvestmentId) : null;

    return TransactionMapper.mapToDisplayData(
      transaction: t,
      account: account,
      category: category,
      client: client,
      project: project,
      travel: travel,
      bill: bill,
      subscription: subscription,
      wishlist: wishlist,
      investment: investment,
      toAccount: toAccount,
    );
  }).toList();
});

final recentTransactionsDisplayProvider = FutureProvider<List<TransactionDisplayData>>((ref) async {
  final recentTransactions = await ref.watch(recentTransactionsProvider.future);
  // We can just reuse the family provider logic by watching it, BUT we need a stable list reference.
  // Actually, we can just watch the family provider with the exact list from recentTransactionsProvider.
  // Since recentTransactionsProvider returns a stable list (until it rebuilds), we can just watch it.
  return ref.watch(transactionsDisplayProvider(recentTransactions).future);
});
