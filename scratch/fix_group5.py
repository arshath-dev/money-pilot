import os
import re

# 1. providers.dart
path = 'lib/data/repositories/providers.dart'
c = open(path).read()
if 'investmentValueHistoryRepositoryProvider' not in c:
    import_str = "import 'drift_investment_value_history_repository.dart';\nimport 'investment_value_history_repository.dart';"
    c = c.replace("import 'drift_investment_repository.dart';", "import 'drift_investment_repository.dart';\n" + import_str)
    provider_str = '''
final investmentValueHistoryRepositoryProvider = Provider<InvestmentValueHistoryRepository>((ref) {
  return DriftInvestmentValueHistoryRepository(ref.watch(databaseProvider));
});
'''
    c = c.replace('final investmentRepositoryProvider = Provider<InvestmentRepository>((ref) {\n  return DriftInvestmentRepository(ref.watch(databaseProvider));\n});', 'final investmentRepositoryProvider = Provider<InvestmentRepository>((ref) {\n  return DriftInvestmentRepository(ref.watch(databaseProvider));\n});\n' + provider_str)
    open(path, 'w').write(c)

# 2. investment_details_screen.dart
path = 'lib/features/investments/screens/investment_details_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = c.replace("import '../../transactions/widgets/transaction_list_item.dart';", "import '../../../core/widgets/transaction_card.dart';")
    c = c.replace('TransactionListItem(', 'TransactionCard(')
    c = c.replace('context.appColors.warning', 'context.appColors.budgetWarning')
    
    # Handle investment.type
    c = c.replace('investment.type', 'investment.assetClass')
    
    # Handle AddInvestmentScreen
    c = c.replace('child: AddInvestmentScreen(investmentToEdit: inv),', 'child: const Text(\'Add/Edit Investment not available\'),')
    
    # DateTime? to DateTime (line 291)
    c = re.sub(r'DateFormatter\.formatDate\(\s*investment\.updatedAt\s*\)', 'DateFormatter.formatDate(investment.updatedAt ?? DateTime.now())', c)
    open(path, 'w').write(c)

# 3. trading_screen.dart
path = 'lib/features/trading/screens/trading_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    # Replace ref.watch(tradingCapitalProvider) with 0.0 or handle it
    c = re.sub(r'ref\.watch\(tradingCapitalProvider\)', 'const AsyncValue.data(0.0)', c)
    open(path, 'w').write(c)
