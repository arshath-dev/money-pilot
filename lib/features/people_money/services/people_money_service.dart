import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/pending_payment_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../data/repositories/pending_payment_repository.dart';

final peopleMoneyServiceProvider = Provider((ref) {
  return PeopleMoneyService(
    ref.read(transactionRepositoryProvider),
    ref.read(pendingPaymentRepositoryProvider),
  );
});

class PeopleMoneyService {
  final TransactionRepository _repo;
  final PendingPaymentRepository _pendingRepo;

  PeopleMoneyService(this._repo, this._pendingRepo);

  /// Adds a new People Money entry (which maps to transactions and pending payments).
  Future<void> addPeopleMoney({
    required String direction, // 'gave_me', 'i_gave', 'they_owe', 'i_owe'
    required String personName,
    required String personType,
    required String moneyNature,
    required double amount,
    required String accountId,
    required DateTime date,
    required String repaymentStatus, // 'not_required', 'repayable', 'uncertain'
    DateTime? dueDate,
    String? note,
    String? linkedClientId,
    String? linkedTravelId,
    String? linkedPendingPaymentId,
  }) async {
    final String txId = const Uuid().v4();
    TransactionModel tx;
    PendingPaymentModel? pendingRecord;

    bool isIncome = direction == 'gave_me' || direction == 'i_owe';

    if (isIncome) {
      tx = TransactionModel(
        id: txId,
        title: note?.isNotEmpty == true ? note : 'Received from $personName',
        type: 'income',
        amount: amount,
        accountId: accountId,
        date: date,
        note: note,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        moneyAction: moneyNature == 'repayment_received' ? 'normal_income' : 'normal_income',
        receivedFromName: personName,
        receivedFromType: personType,
        peopleMoneyNature: moneyNature,
        repaymentStatus: repaymentStatus,
        linkedClientId: linkedClientId,
        linkedTravelId: linkedTravelId,
        linkedPendingPaymentId: linkedPendingPaymentId,
      );

      // If they gave me money and I NEED TO REPAY, it's a PAYABLE
      if (repaymentStatus == 'repayable') {
        pendingRecord = PendingPaymentModel(
          id: const Uuid().v4(),
          type: 'payable',
          amount: amount,
          remainingAmount: amount,
          dueDate: dueDate ?? DateTime.now().add(const Duration(days: 30)),
          status: 'pending',
          personOrClient: personName,
          note: 'Owe $personName',
          linkedTransactionId: txId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    } else {
      tx = TransactionModel(
        id: txId,
        title: note?.isNotEmpty == true ? note : 'Sent to $personName',
        type: 'expense',
        amount: amount,
        accountId: accountId,
        date: date,
        note: note,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        moneyAction: 'normal_expense',
        paidToName: personName,
        paidToType: personType,
        peopleMoneyNature: moneyNature,
        repaymentStatus: repaymentStatus,
        linkedClientId: linkedClientId,
        linkedTravelId: linkedTravelId,
        linkedPendingPaymentId: linkedPendingPaymentId,
      );

      // If I gave them money and THEY NEED TO REPAY ME, it's a RECEIVABLE
      if (repaymentStatus == 'repayable') {
        pendingRecord = PendingPaymentModel(
          id: const Uuid().v4(),
          type: 'receivable',
          amount: amount,
          remainingAmount: amount,
          dueDate: dueDate ?? DateTime.now().add(const Duration(days: 30)),
          status: 'pending',
          personOrClient: personName,
          note: '$personName owes me',
          linkedTransactionId: txId,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    }

    if (linkedPendingPaymentId != null) {
      await _repo.settlePendingPayment(linkedPendingPaymentId, tx);
      if (pendingRecord != null) {
        await _pendingRepo.insertPendingPayment(pendingRecord);
      }
    } else if (pendingRecord != null) {
      await _repo.insertTransactionWithBalanceUpdate(tx);
      await _pendingRepo.insertPendingPayment(pendingRecord);
    } else {
      await _repo.insertTransactionWithBalanceUpdate(tx);
    }
  }

  /// Converts an uncertain transaction to a repayable transaction and creates the corresponding pending payment
  Future<void> markUncertainAsRepayable(TransactionModel tx, DateTime? dueDate, String? note) async {
    if (tx.repaymentStatus != 'uncertain') return;

    final updatedTx = tx.copyWith(
      repaymentStatus: 'repayable',
      updatedAt: DateTime.now(),
    );
    
    // Update the transaction in DB
    await _repo.updateTransaction(updatedTx);

    // Create the pending payment
    bool isIncome = tx.type == 'income';
    final pendingRecord = PendingPaymentModel(
      id: const Uuid().v4(),
      type: isIncome ? 'payable' : 'receivable',
      amount: tx.amount,
      remainingAmount: tx.amount,
      dueDate: dueDate ?? DateTime.now(),
      status: 'pending',
      personOrClient: (isIncome ? tx.receivedFromName : tx.paidToName) ?? 'Unknown',
      note: note?.isNotEmpty == true ? note! : (isIncome ? 'Owe ${tx.receivedFromName}' : '${tx.paidToName} owes me'),
      linkedTransactionId: tx.id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _pendingRepo.insertPendingPayment(pendingRecord);
  }

  /// Converts an uncertain transaction to not required (no pending payment needed)
  Future<void> markUncertainAsNotRequired(TransactionModel tx) async {
    if (tx.repaymentStatus != 'uncertain') return;

    final updatedTx = tx.copyWith(
      repaymentStatus: 'not_required',
      updatedAt: DateTime.now(),
    );
    
    await _repo.updateTransaction(updatedTx);
  }

  /// Logs a repayment for a specific pending payment
  Future<void> logRepayment({
    required PendingPaymentModel pendingPayment,
    required double amount,
    required String accountId,
    required DateTime date,
    String? note,
  }) async {
    bool isPayable = pendingPayment.type == 'payable';
    
    final txId = const Uuid().v4();
    final tx = TransactionModel(
      id: txId,
      title: note?.isNotEmpty == true ? note : (isPayable ? 'Repayment to ${pendingPayment.personOrClient}' : 'Repayment from ${pendingPayment.personOrClient}'),
      type: isPayable ? 'expense' : 'income',
      amount: amount,
      accountId: accountId,
      date: date,
      note: note,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      moneyAction: isPayable ? 'people_repayment' : 'normal_income',
      paidToName: isPayable ? pendingPayment.personOrClient : null,
      receivedFromName: isPayable ? null : pendingPayment.personOrClient,
      peopleMoneyNature: isPayable ? 'repayment_paid' : 'repayment_received',
      repaymentStatus: 'not_required', // Already settling it
      linkedPendingPaymentId: pendingPayment.id,
    );

    // This method handles inserting the transaction, adjusting balances, and reducing the remaining amount of the pending payment
    await _repo.settlePendingPayment(pendingPayment.id, tx);
  }
}
