import os
import re

# 1. budget_model.dart
path = 'lib/data/models/budget_model.dart'
if os.path.exists(path):
    c = open(path).read()
    c = c.replace('bool clearDeletedAt = False', 'bool clearDeletedAt = false')
    open(path, 'w').write(c)

# 2. transaction_card.dart
path = 'lib/core/widgets/transaction_card.dart'
if os.path.exists(path):
    c = open(path).read()
    c = c.replace('Text(accountName,', 'Text(accountName ?? \\"\\",')
    c = c.replace('Text(categoryName,', 'Text(categoryName ?? \\"\\",')
    open(path, 'w').write(c)

# 3. providers.dart
path = 'lib/data/repositories/providers.dart'
if os.path.exists(path):
    c = open(path).read()
    
    if 'import \\'goal_repository.dart\\';' not in c:
        c = c.replace('import \\'drift_wishlist_repository.dart\\';', 'import \\'drift_wishlist_repository.dart\\';\\nimport \\'goal_repository.dart\\';\\nimport \\'drift_goal_repository.dart\\';')
    
    c = re.sub(r'final billRepositoryProvider.*?\}\);\\n', '', c, flags=re.DOTALL)
    c = re.sub(r'final subscriptionRepositoryProvider.*?\}\);\\n', '', c, flags=re.DOTALL)
    c = re.sub(r'final pendingPaymentRepositoryProvider.*?\}\);\\n', '', c, flags=re.DOTALL)
    c = re.sub(r'final wishlistRepositoryProvider.*?\}\);\\n', '', c, flags=re.DOTALL)
    c = re.sub(r'final investmentRepositoryProvider.*?\}\);\\n', '', c, flags=re.DOTALL)
    
    readd = '''
final billRepositoryProvider = Provider<BillRepository>((ref) {
  return DriftBillRepository(ref.watch(databaseProvider));
});
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return DriftSubscriptionRepository(ref.watch(databaseProvider));
});
final pendingPaymentRepositoryProvider = Provider<PendingPaymentRepository>((ref) {
  return DriftPendingPaymentRepository(ref.watch(databaseProvider));
});
final wishlistRepositoryProvider = Provider<WishlistRepository>((ref) {
  return DriftWishlistRepository(ref.watch(databaseProvider));
});
final investmentRepositoryProvider = Provider<InvestmentRepository>((ref) {
  return DriftInvestmentRepository(ref.watch(databaseProvider));
});
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return DriftGoalRepository(ref.watch(databaseProvider));
});
'''
    c = c + readd
    open(path, 'w').write(c)
