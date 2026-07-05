import 'package:drift/drift.dart';
import '../../data/local/app_database.dart';

enum DataHealthStatus {
  healthy,
  warning,
  danger,
  unknown,
}

enum DataHealthActionType {
  recalculateBalances,
  openBackup,
  reviewIssues,
}

class DataHealthItem {
  final String id;
  final String title;
  final DataHealthStatus status;
  final String description;
  final int issueCount;
  final DataHealthActionType? actionType;

  DataHealthItem({
    required this.id,
    required this.title,
    required this.status,
    required this.description,
    required this.issueCount,
    this.actionType,
  });
}

class DataHealthService {
  final AppDatabase _db;

  DataHealthService(this._db);

  Future<List<DataHealthItem>> runChecks() async {
    final List<DataHealthItem> results = [];

    // 1. Account Balances Check
    results.add(await _checkAccountBalances());

    // 2. Broken Links Check
    results.add(await _checkBrokenLinks());

    // 3. Invalid Transfers Check
    results.add(await _checkInvalidTransfers());

    // 4. Data Quality Check (Amount <= 0, Missing moneyAction, Soft-deleted)
    results.add(await _checkDataQuality());

    // 5. Backup Status Check
    results.add(await _checkBackupStatus());

    // 6. Database Summary Check
    results.add(await _checkDatabaseSummary());

    return results;
  }

  Future<DataHealthItem> _checkAccountBalances() async {
    final accounts = await _db.select(_db.accounts).get();
    final transactions = await _db.select(_db.transactions).get();

    int mismatchCount = 0;

    for (final account in accounts) {
      double expectedBalance = 0;
      final accountTx = transactions.where((t) => t.accountId == account.id || t.toAccountId == account.id).toList();

      for (final t in accountTx) {
        if (t.deletedAt != null) continue;

        if (t.type == 'income' && t.accountId == account.id) {
          expectedBalance += t.amount;
        } else if (t.type == 'expense' && t.accountId == account.id) {
          expectedBalance -= t.amount;
        } else if (t.type == 'transfer') {
          if (t.accountId == account.id) {
            expectedBalance -= t.amount;
          }
          if (t.toAccountId == account.id) {
            expectedBalance += t.amount;
          }
        }
      }

      // Allow small floating point precision differences
      if ((account.currentBalance - expectedBalance).abs() > 0.01) {
        mismatchCount++;
      }
    }

    if (mismatchCount > 0) {
      return DataHealthItem(
        id: 'account_balances',
        title: 'Account Balances',
        status: DataHealthStatus.danger,
        description: '$mismatchCount account(s) have mismatched balances.',
        issueCount: mismatchCount,
        actionType: DataHealthActionType.recalculateBalances,
      );
    }

    return DataHealthItem(
      id: 'account_balances',
      title: 'Account Balances',
      status: DataHealthStatus.healthy,
      description: 'All account balances match transaction records.',
      issueCount: 0,
    );
  }

  Future<DataHealthItem> _checkBrokenLinks() async {
    final transactions = await _db.select(_db.transactions).get();
    
    final categories = await _db.select(_db.categories).get();
    final categoryIds = categories.map((e) => e.id).toSet();
    
    final accounts = await _db.select(_db.accounts).get();
    final accountIds = accounts.map((e) => e.id).toSet();

    final lifeAreas = await _db.select(_db.lifeAreas).get();
    final lifeAreaNames = lifeAreas.map((e) => e.name).toSet();
    
    final bills = await _db.select(_db.bills).get();
    final billIds = bills.map((e) => e.id).toSet();
    
    final subs = await _db.select(_db.subscriptions).get();
    final subIds = subs.map((e) => e.id).toSet();
    
    final travels = await _db.select(_db.travels).get();
    final travelIds = travels.map((e) => e.id).toSet();
    
    final clients = await _db.select(_db.clients).get();
    final clientIds = clients.map((e) => e.id).toSet();
    
    final projects = await _db.select(_db.projects).get();
    final projectIds = projects.map((e) => e.id).toSet();
    
    final wishlists = await _db.select(_db.wishlist).get();
    final wishlistIds = wishlists.map((e) => e.id).toSet();

    int missingCategory = 0;
    int missingAccount = 0;
    int missingLifeArea = 0;
    int brokenBill = 0;
    int brokenSub = 0;
    int brokenTravel = 0;
    int brokenClient = 0;
    int brokenProject = 0;
    int brokenWishlist = 0;

    for (final t in transactions) {
      if (t.categoryId != null && !categoryIds.contains(t.categoryId)) missingCategory++;
      if (!accountIds.contains(t.accountId)) missingAccount++;
      if (t.lifeArea != null && !lifeAreaNames.contains(t.lifeArea)) missingLifeArea++;
      
      if (t.linkedBillId != null && !billIds.contains(t.linkedBillId)) brokenBill++;
      if (t.linkedSubscriptionId != null && !subIds.contains(t.linkedSubscriptionId)) brokenSub++;
      if (t.linkedTravelId != null && !travelIds.contains(t.linkedTravelId)) brokenTravel++;
      if (t.linkedClientId != null && !clientIds.contains(t.linkedClientId)) brokenClient++;
      if (t.linkedProjectId != null && !projectIds.contains(t.linkedProjectId)) brokenProject++;
      if (t.linkedWishlistId != null && !wishlistIds.contains(t.linkedWishlistId)) brokenWishlist++;
    }

    final totalIssues = missingCategory + missingAccount + missingLifeArea + brokenBill + brokenSub + brokenTravel + brokenClient + brokenProject + brokenWishlist;

    if (totalIssues > 0) {
      final List<String> details = [];
      if (missingAccount > 0) details.add('$missingAccount tx missing account');
      if (missingCategory > 0) details.add('$missingCategory tx missing category');
      if (missingLifeArea > 0) details.add('$missingLifeArea tx missing life area');
      if (brokenBill > 0) details.add('$brokenBill broken bill links');
      if (brokenSub > 0) details.add('$brokenSub broken sub links');
      if (brokenTravel > 0) details.add('$brokenTravel broken travel links');
      if (brokenClient > 0) details.add('$brokenClient broken client links');
      if (brokenProject > 0) details.add('$brokenProject broken project links');
      if (brokenWishlist > 0) details.add('$brokenWishlist broken wishlist links');

      return DataHealthItem(
        id: 'broken_links',
        title: 'Broken Links',
        status: DataHealthStatus.warning,
        description: details.join('\n'),
        issueCount: totalIssues,
      );
    }

    return DataHealthItem(
      id: 'broken_links',
      title: 'Broken Links',
      status: DataHealthStatus.healthy,
      description: 'No broken relational links found.',
      issueCount: 0,
    );
  }

  Future<DataHealthItem> _checkInvalidTransfers() async {
    final transactions = await _db.select(_db.transactions).get();
    int invalidCount = 0;

    for (final t in transactions) {
      if (t.type == 'transfer') {
        if (t.toAccountId == null || t.toAccountId!.isEmpty) {
          invalidCount++;
        } else if (t.accountId == t.toAccountId) {
          invalidCount++;
        }
      }
    }

    if (invalidCount > 0) {
      return DataHealthItem(
        id: 'invalid_transfers',
        title: 'Invalid Transfers',
        status: DataHealthStatus.danger,
        description: '$invalidCount transfer(s) are missing a destination account or link to the same account.',
        issueCount: invalidCount,
      );
    }

    return DataHealthItem(
      id: 'invalid_transfers',
      title: 'Invalid Transfers',
      status: DataHealthStatus.healthy,
      description: 'All transfers are valid.',
      issueCount: 0,
    );
  }

  Future<DataHealthItem> _checkDataQuality() async {
    final transactions = await _db.select(_db.transactions).get();
    int zeroOrNegative = 0;
    int missingMoneyAction = 0;
    int softDeleted = 0;

    for (final t in transactions) {
      if (t.amount <= 0) zeroOrNegative++;
      if (t.moneyAction.isEmpty) missingMoneyAction++;
      if (t.deletedAt != null) softDeleted++;
    }

    final total = zeroOrNegative + missingMoneyAction + softDeleted;

    if (total > 0) {
      final List<String> details = [];
      if (zeroOrNegative > 0) details.add('$zeroOrNegative tx with amount <= 0');
      if (missingMoneyAction > 0) details.add('$missingMoneyAction tx with invalid moneyAction');
      if (softDeleted > 0) details.add('$softDeleted soft-deleted tx awaiting sync or purge');

      return DataHealthItem(
        id: 'data_quality',
        title: 'Data Quality',
        status: DataHealthStatus.warning,
        description: details.join('\n'),
        issueCount: total,
      );
    }

    return DataHealthItem(
      id: 'data_quality',
      title: 'Data Quality',
      status: DataHealthStatus.healthy,
      description: 'Transaction data looks clean and valid.',
      issueCount: 0,
    );
  }

  Future<DataHealthItem> _checkBackupStatus() async {
    final logs = await (_db.select(_db.backupLogsTable)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)])
          ..limit(1))
        .get();

    if (logs.isEmpty) {
      return DataHealthItem(
        id: 'backup_status',
        title: 'Backup Status',
        status: DataHealthStatus.danger,
        description: 'No backups have ever been made.',
        issueCount: 1,
        actionType: DataHealthActionType.openBackup,
      );
    }

    final lastBackup = logs.first;
    if (lastBackup.status != 'success') {
      return DataHealthItem(
        id: 'backup_status',
        title: 'Backup Status',
        status: DataHealthStatus.danger,
        description: 'Last backup attempt failed.',
        issueCount: 1,
        actionType: DataHealthActionType.openBackup,
      );
    }

    final daysSince = DateTime.now().difference(lastBackup.createdAt).inDays;
    if (daysSince > 7) {
      return DataHealthItem(
        id: 'backup_status',
        title: 'Backup Status',
        status: DataHealthStatus.warning,
        description: 'Last backup was $daysSince days ago.',
        issueCount: 1,
        actionType: DataHealthActionType.openBackup,
      );
    }

    return DataHealthItem(
      id: 'backup_status',
      title: 'Backup Status',
      status: DataHealthStatus.healthy,
      description: 'Last backup: ${daysSince == 0 ? 'Today' : '$daysSince days ago'}.',
      issueCount: 0,
      actionType: DataHealthActionType.openBackup,
    );
  }

  Future<DataHealthItem> _checkDatabaseSummary() async {
    final txCount = await _db.transactions.count().getSingle();
    final accCount = await _db.accounts.count().getSingle();
    final catCount = await _db.categories.count().getSingle();
    final billCount = await _db.bills.count().getSingle();

    return DataHealthItem(
      id: 'database_summary',
      title: 'Database Summary',
      status: DataHealthStatus.healthy,
      description: '$txCount transactions\n$accCount accounts\n$catCount categories\n$billCount bills',
      issueCount: 0,
    );
  }
}
