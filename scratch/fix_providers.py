import os
import re

path = 'lib/data/repositories/providers.dart'
c = open(path).read()

# Add goal repository imports
if "import 'goal_repository.dart';" not in c:
    c = c.replace("import 'drift_wishlist_repository.dart';", "import 'drift_wishlist_repository.dart';\nimport 'goal_repository.dart';\nimport 'drift_goal_repository.dart';")

# The file has multiple identical definitions of billRepositoryProvider, etc.
c = re.sub(r'final billRepositoryProvider.*?\n\}\);\n', '', c, flags=re.DOTALL)
c = re.sub(r'final subscriptionRepositoryProvider.*?\n\}\);\n', '', c, flags=re.DOTALL)
c = re.sub(r'final pendingPaymentRepositoryProvider.*?\n\}\);\n', '', c, flags=re.DOTALL)
c = re.sub(r'final wishlistRepositoryProvider.*?\n\}\);\n', '', c, flags=re.DOTALL)
c = re.sub(r'final investmentRepositoryProvider.*?\n\}\);\n', '', c, flags=re.DOTALL)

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

# Add them right before accountRepositoryProvider
c = c.replace('final accountRepositoryProvider', readd + '\nfinal accountRepositoryProvider')

open(path, 'w').write(c)

print("Fixed providers")
