class ParsedTransactionDraft {
  final String title;
  final double amount;
  final String type; // 'income', 'expense', 'transfer'
  final String moneyAction;
  final String? accountId;
  final String? toAccountId;
  final String? categoryId;
  final String? lifeArea;
  final String? needWantType;
  final String? spendingNature;
  final String? receivedFromName;
  final String? receivedFromType;
  final String? paidToName;
  final String? paidToType;
  final String? peopleMoneyNature;
  final String? repaymentStatus;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedTravelId;
  final String? linkedSubscriptionId;
  final String? linkedBillId;
  final DateTime date;
  final String? note;
  final double confidence;
  final List<String> missingFields;
  final String parserSource; // 'local', 'gemini', 'manual'

  ParsedTransactionDraft({
    this.title = '',
    this.amount = 0.0,
    this.type = 'expense',
    this.moneyAction = 'normal_expense',
    this.accountId,
    this.toAccountId,
    this.categoryId,
    this.lifeArea,
    this.needWantType,
    this.spendingNature,
    this.receivedFromName,
    this.receivedFromType,
    this.paidToName,
    this.paidToType,
    this.peopleMoneyNature,
    this.repaymentStatus,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedTravelId,
    this.linkedSubscriptionId,
    this.linkedBillId,
    DateTime? date,
    this.note,
    this.confidence = 0.0,
    this.missingFields = const [],
    this.parserSource = 'local',
  }) : date = date ?? DateTime.now();

  ParsedTransactionDraft copyWith({
    String? title,
    double? amount,
    String? type,
    String? moneyAction,
    String? accountId,
    String? toAccountId,
    String? categoryId,
    String? lifeArea,
    String? needWantType,
    String? spendingNature,
    String? receivedFromName,
    String? receivedFromType,
    String? paidToName,
    String? paidToType,
    String? peopleMoneyNature,
    String? repaymentStatus,
    String? linkedClientId,
    String? linkedProjectId,
    String? linkedTravelId,
    String? linkedSubscriptionId,
    String? linkedBillId,
    DateTime? date,
    String? note,
    double? confidence,
    List<String>? missingFields,
    String? parserSource,
  }) {
    return ParsedTransactionDraft(
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      moneyAction: moneyAction ?? this.moneyAction,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      categoryId: categoryId ?? this.categoryId,
      lifeArea: lifeArea ?? this.lifeArea,
      needWantType: needWantType ?? this.needWantType,
      spendingNature: spendingNature ?? this.spendingNature,
      receivedFromName: receivedFromName ?? this.receivedFromName,
      receivedFromType: receivedFromType ?? this.receivedFromType,
      paidToName: paidToName ?? this.paidToName,
      paidToType: paidToType ?? this.paidToType,
      peopleMoneyNature: peopleMoneyNature ?? this.peopleMoneyNature,
      repaymentStatus: repaymentStatus ?? this.repaymentStatus,
      linkedClientId: linkedClientId ?? this.linkedClientId,
      linkedProjectId: linkedProjectId ?? this.linkedProjectId,
      linkedTravelId: linkedTravelId ?? this.linkedTravelId,
      linkedSubscriptionId: linkedSubscriptionId ?? this.linkedSubscriptionId,
      linkedBillId: linkedBillId ?? this.linkedBillId,
      date: date ?? this.date,
      note: note ?? this.note,
      confidence: confidence ?? this.confidence,
      missingFields: missingFields ?? this.missingFields,
      parserSource: parserSource ?? this.parserSource,
    );
  }
}
