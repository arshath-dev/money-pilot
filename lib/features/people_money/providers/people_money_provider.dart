import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../../pending/providers/pending_payments_provider.dart';

final peopleMoneyFiltersProvider = StateProvider<String>((ref) => 'All');

class PersonLedgerModel {
  final String personKey; // Normalized: lowercase trimmed name
  final String displayName;
  final String personType;
  final double totalReceived;
  final double totalGiven;
  final double iOwe;
  final double owesMe;
  final double uncertain;
  final double repaid;
  final List<TransactionModel> transactions;
  final List<PendingPaymentModel> pendingRecords;

  double get netBalance => owesMe - iOwe;

  PersonLedgerModel({
    required this.personKey,
    required this.displayName,
    required this.personType,
    this.totalReceived = 0,
    this.totalGiven = 0,
    this.iOwe = 0,
    this.owesMe = 0,
    this.uncertain = 0,
    this.repaid = 0,
    required this.transactions,
    required this.pendingRecords,
  });

  PersonLedgerModel copyWith({
    double? totalReceived,
    double? totalGiven,
    double? iOwe,
    double? owesMe,
    double? uncertain,
    double? repaid,
    List<TransactionModel>? transactions,
    List<PendingPaymentModel>? pendingRecords,
  }) {
    return PersonLedgerModel(
      personKey: personKey,
      displayName: displayName,
      personType: personType,
      totalReceived: totalReceived ?? this.totalReceived,
      totalGiven: totalGiven ?? this.totalGiven,
      iOwe: iOwe ?? this.iOwe,
      owesMe: owesMe ?? this.owesMe,
      uncertain: uncertain ?? this.uncertain,
      repaid: repaid ?? this.repaid,
      transactions: transactions ?? this.transactions,
      pendingRecords: pendingRecords ?? this.pendingRecords,
    );
  }
}

class PeopleMoneySummary {
  final double receivedThisMonth;
  final double iOweTotal;
  final double owesMeTotal;
  final double uncertainTotal;
  final double repaidThisMonth;

  PeopleMoneySummary({
    this.receivedThisMonth = 0,
    this.iOweTotal = 0,
    this.owesMeTotal = 0,
    this.uncertainTotal = 0,
    this.repaidThisMonth = 0,
  });
}

final peopleLedgerProvider = FutureProvider<List<PersonLedgerModel>>((ref) async {
  final transactions = await ref.watch(transactionsProvider.future);
  final pending = await ref.watch(pendingPaymentsProvider.future);
  
  final Map<String, PersonLedgerModel> ledgers = {};

  // Process Transactions
  for (final t in transactions) {
    bool hasPerson = t.receivedFromName != null || t.paidToName != null;
    if (!hasPerson) continue;

    String rawName = (t.receivedFromName ?? t.paidToName)!;
    String personKey = rawName.trim().toLowerCase();
    String type = (t.receivedFromType ?? t.paidToType) ?? 'other';

    if (!ledgers.containsKey(personKey)) {
      ledgers[personKey] = PersonLedgerModel(
        personKey: personKey,
        displayName: rawName.trim(),
        personType: type,
        transactions: [],
        pendingRecords: [],
      );
    }

    final ledger = ledgers[personKey]!;
    double newReceived = ledger.totalReceived;
    double newGiven = ledger.totalGiven;
    double newUncertain = ledger.uncertain;
    double newRepaid = ledger.repaid;
    
    if (t.type == 'income') {
      newReceived += t.amount;
    } else if (t.type == 'expense') {
      newGiven += t.amount;
    }

    if (t.repaymentStatus == 'uncertain') {
      newUncertain += t.amount;
    }

    if (t.peopleMoneyNature == 'repayment_paid' || t.peopleMoneyNature == 'repayment_received') {
      newRepaid += t.amount;
    }

    ledgers[personKey] = ledger.copyWith(
      totalReceived: newReceived,
      totalGiven: newGiven,
      uncertain: newUncertain,
      repaid: newRepaid,
      transactions: [...ledger.transactions, t]..sort((a, b) => b.date.compareTo(a.date)),
    );
  }

  // Process Pending Payments
  for (final p in pending) {
    if (p.personOrClient.isEmpty) continue;
    
    String rawName = p.personOrClient;
    String personKey = rawName.trim().toLowerCase();
    
    if (!ledgers.containsKey(personKey)) {
      ledgers[personKey] = PersonLedgerModel(
        personKey: personKey,
        displayName: rawName.trim(),
        personType: 'other', // Default if only found in pending
        transactions: [],
        pendingRecords: [],
      );
    }

    final ledger = ledgers[personKey]!;
    double newIOwe = ledger.iOwe;
    double newOwesMe = ledger.owesMe;

    if (p.status != 'settled') {
      final remaining = p.remainingAmount ?? p.amount;
      if (p.type == 'payable') {
        newIOwe += remaining;
      } else if (p.type == 'receivable') {
        newOwesMe += remaining;
      }
    }

    ledgers[personKey] = ledger.copyWith(
      iOwe: newIOwe,
      owesMe: newOwesMe,
      pendingRecords: [...ledger.pendingRecords, p]..sort((a, b) => b.dueDate.compareTo(a.dueDate)),
    );
  }

  return ledgers.values.toList();
});

final filteredPeopleLedgerProvider = FutureProvider<List<PersonLedgerModel>>((ref) async {
  final ledgers = await ref.watch(peopleLedgerProvider.future);
  final filter = ref.watch(peopleMoneyFiltersProvider);
  
  if (filter == 'All') return ledgers;
  
  return ledgers.where((l) {
    if (filter == 'Received') return l.totalReceived > 0;
    if (filter == 'I owe') return l.iOwe > 0;
    if (filter == 'Owes me') return l.owesMe > 0;
    if (filter == 'Uncertain') return l.uncertain > 0;
    if (filter == 'Family') return l.personType == 'family' || l.personType == 'father' || l.personType == 'mother';
    if (filter == 'Friends') return l.personType == 'friend';
    if (filter == 'Girlfriend') return l.personType == 'girlfriend';
    if (filter == 'Clients') return l.personType == 'client';
    return true;
  }).toList();
});

final peopleMoneySummaryProvider = FutureProvider<PeopleMoneySummary>((ref) async {
  final ledgers = await ref.watch(peopleLedgerProvider.future);
  
  double receivedThisMonth = 0;
  double iOweTotal = 0;
  double owesMeTotal = 0;
  double uncertainTotal = 0;
  double repaidThisMonth = 0;
  
  final now = DateTime.now();
  
  for (final l in ledgers) {
    iOweTotal += l.iOwe;
    owesMeTotal += l.owesMe;
    uncertainTotal += l.uncertain;
    
    for (final t in l.transactions) {
      if (t.date.year == now.year && t.date.month == now.month) {
        if (t.type == 'income') {
          receivedThisMonth += t.amount;
        }
        if (t.peopleMoneyNature == 'repayment_paid' || t.peopleMoneyNature == 'repayment_received') {
          repaidThisMonth += t.amount;
        }
      }
    }
  }
  
  return PeopleMoneySummary(
    receivedThisMonth: receivedThisMonth,
    iOweTotal: iOweTotal,
    owesMeTotal: owesMeTotal,
    uncertainTotal: uncertainTotal,
    repaidThisMonth: repaidThisMonth,
  );
});
