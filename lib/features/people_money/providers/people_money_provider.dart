import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/transaction_model.dart';
import '../../transactions/providers/transactions_provider.dart';

final peopleMoneyFiltersProvider = StateProvider<String>((ref) => 'All');

final peopleMoneyProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final transactions = await ref.watch(transactionsProvider.future);
  final filter = ref.watch(peopleMoneyFiltersProvider);
  
  // Filter core income from people logic
  final peopleMoneyTransactions = transactions.where((t) {
    if (t.type != 'income') return false;
    
    final hasPersonContext = t.receivedFromName != null || 
                             t.linkedPendingPaymentId != null || 
                             t.linkedClientId != null || 
                             t.linkedTravelId != null ||
                             t.moneyAction == 'client_payment' || 
                             t.moneyAction == 'travel_split_received';
                             
    return hasPersonContext;
  }).toList();
  
  if (filter == 'All') return peopleMoneyTransactions;
  
  return peopleMoneyTransactions.where((t) {
    if (filter == 'Pending Settlements') return t.linkedPendingPaymentId != null;
    if (filter == 'Clients') return t.linkedClientId != null || t.moneyAction == 'client_payment' || t.receivedFromType == 'client';
    if (filter == 'Travel') return t.linkedTravelId != null || t.moneyAction == 'travel_split_received' || t.receivedFromType == 'travel_member';
    if (filter == 'Friends') return t.receivedFromType == 'friend';
    if (filter == 'Family') return t.receivedFromType == 'family';
    if (filter == 'Gifts / Support') return t.receivedFromType == 'gift' || t.moneyAction == 'gift';
    if (filter == 'This Month') {
      final now = DateTime.now();
      return t.date.year == now.year && t.date.month == now.month;
    }
    return true;
  }).toList();
});

class PeopleMoneySummary {
  final double receivedThisMonth;
  final double clientMoneyReceived;
  final double travelSplitReceived;
  final String topSender;

  PeopleMoneySummary({
    this.receivedThisMonth = 0,
    this.clientMoneyReceived = 0,
    this.travelSplitReceived = 0,
    this.topSender = 'None',
  });
}

final peopleMoneySummaryProvider = FutureProvider<PeopleMoneySummary>((ref) async {
  final pmTransactions = await ref.watch(peopleMoneyProvider.future);
  
  double thisMonth = 0;
  double clientMoney = 0;
  double travelSplit = 0;
  
  final Map<String, double> senders = {};
  
  final now = DateTime.now();
  
  for (final t in pmTransactions) {
    if (t.date.year == now.year && t.date.month == now.month) {
      thisMonth += t.amount;
    }
    
    if (t.linkedClientId != null || t.moneyAction == 'client_payment' || t.receivedFromType == 'client') {
      clientMoney += t.amount;
    }
    
    if (t.linkedTravelId != null || t.moneyAction == 'travel_split_received' || t.receivedFromType == 'travel_member') {
      travelSplit += t.amount;
    }
    
    String senderName = 'Unknown';
    if (t.receivedFromName != null && t.receivedFromName!.isNotEmpty) {
      senderName = t.receivedFromName!;
    } else if (t.linkedClientId != null) {
      senderName = 'Client'; // We can't synchronously resolve this without joining, keep it simple for now
    }
    
    if (senderName != 'Unknown') {
      senders[senderName] = (senders[senderName] ?? 0) + t.amount;
    }
  }
  
  String topSender = 'None';
  double maxAmount = 0;
  senders.forEach((key, value) {
    if (value > maxAmount) {
      maxAmount = value;
      topSender = key;
    }
  });
  
  return PeopleMoneySummary(
    receivedThisMonth: thisMonth,
    clientMoneyReceived: clientMoney,
    travelSplitReceived: travelSplit,
    topSender: topSender,
  );
});
