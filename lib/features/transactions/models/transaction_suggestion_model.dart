class TransactionSuggestion {
  final String? moneyAction;
  final String? type;
  final String? categoryId;
  final String? categoryName;
  final String? lifeArea;
  final String? needWantType;
  final String? spendingNature;
  final String? accountId;
  final String? linkedClientId;
  final String? linkedProjectId;
  final String? linkedTravelId;
  final String? receivedFromName;
  final String? paidToName;
  final double confidence;
  final String reason;

  TransactionSuggestion({
    this.moneyAction,
    this.type,
    this.categoryId,
    this.categoryName,
    this.lifeArea,
    this.needWantType,
    this.spendingNature,
    this.accountId,
    this.linkedClientId,
    this.linkedProjectId,
    this.linkedTravelId,
    this.receivedFromName,
    this.paidToName,
    required this.confidence,
    required this.reason,
  });
}
