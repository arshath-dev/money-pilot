import re
import os

# 1. Fix add_pending_payment_screen.dart
path = 'lib/features/pending/screens/add_pending_payment_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = re.sub(r'accountsAsync\.when\([\s\S]*?error: \(_, __\) => const Text\(\'Error loading accounts\'\),\s*\),', 'const SizedBox.shrink(),', c)
    open(path, 'w').write(c)

# 2. Fix pending_payment_details_screen.dart
path = 'lib/features/pending/screens/pending_payment_details_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = re.sub(r'StatusBadge\(.*?status:\s*payment\.status,\s*\)', r'StatusBadge(status: payment.status, label: payment.status)', c, flags=re.DOTALL)
    # Also "Undefined name 'backgroundColor'" on line 66.
    c = re.sub(r'backgroundColor: backgroundColor', r'backgroundColor: Colors.grey', c)
    open(path, 'w').write(c)

# 3. Fix subscription_details_screen.dart missing import for TransactionCard
path = 'lib/features/subscriptions/screens/subscription_details_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    if 'import \'../../../core/widgets/transaction_card.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../../core/widgets/transaction_card.dart\';')
    open(path, 'w').write(c)

print("Fixed")
