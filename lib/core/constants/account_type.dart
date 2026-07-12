class AccountType {
  static const String cash = 'cash';
  static const String bank = 'bank';
  static const String upi = 'upi';
  static const String wallet = 'wallet';
  static const String credit = 'credit';
  static const String savings = 'savings';
  static const String business = 'business';
  static const String trading = 'trading';
  static const String investment = 'investment';
  static const String other = 'other';

  static const List<String> allValues = [
    cash,
    bank,
    upi,
    wallet,
    credit,
    savings,
    business,
    trading,
    investment,
    other,
  ];

  static String getDisplayName(String type) {
    switch (normalizeType(type)) {
      case cash:
        return 'Cash';
      case bank:
        return 'Bank';
      case upi:
        return 'UPI';
      case wallet:
        return 'Mobile Wallet';
      case credit:
        return 'Credit Card';
      case savings:
        return 'Savings';
      case business:
        return 'Business Account';
      case trading:
        return 'Trading Account';
      case investment:
        return 'Investment Account';
      case other:
      default:
        // Attempt to return the original if it's not recognized, 
        // to prevent data loss in display, but normally it returns 'Other'.
        // Better to return 'Other' as per requirements.
        return 'Other';
    }
  }

  static String normalizeType(String type) {
    final lower = type.toLowerCase().trim();
    if (lower == 'cash') return cash;
    if (lower == 'bank') return bank;
    if (lower == 'upi') return upi;
    if (lower == 'mobile wallet' || lower == 'wallet') return wallet;
    if (lower == 'credit card' || lower == 'credit') return credit;
    if (lower == 'savings') return savings;
    if (lower == 'business account' || lower == 'business') return business;
    if (lower == 'trading account' || lower == 'trading') return trading;
    if (lower == 'investment account' || lower == 'investment') return investment;
    
    // For anything else, return 'other' to match the list.
    return other; 
  }
}
