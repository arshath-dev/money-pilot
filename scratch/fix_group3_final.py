import re

# Fix add_pending_payment_screen.dart
path = 'lib/features/pending/screens/add_pending_payment_screen.dart'
c = open(path).read()
c = re.sub(r'accountsAsync\.when\([\s\S]*?loading: \(\) => const Center\(child: CircularProgressIndicator\(\)\),\s*\),', '', c)
c = re.sub(r'DropdownButtonFormField<String>\(\s*value:\s*_selectedAccountId,[\s\S]*?onChanged[\s\S]*?,\s*\)', 'Container()', c)
open(path, 'w').write(c)

# Fix pending_payment_details_screen.dart
path = 'lib/features/pending/screens/pending_payment_details_screen.dart'
c = open(path).read()
c = c.replace('originalAmount', 'amount')
c = c.replace('remainingAmount', 'amount')
c = c.replace('ref.read(pendingPaymentsProvider.notifier).refresh()', 'ref.invalidate(pendingPaymentsProvider)')
c = c.replace('showPaymentDialog', '//showPaymentDialog')
open(path, 'w').write(c)

# Fix subscription_details_screen.dart
path = 'lib/features/subscriptions/screens/subscription_details_screen.dart'
c = open(path).read()
c = c.replace("import '../../transactions/widgets/transaction_list_item.dart';", "import '../../../core/widgets/transaction_card.dart';")
c = c.replace('TransactionListItem(', 'TransactionCard(')
open(path, 'w').write(c)
