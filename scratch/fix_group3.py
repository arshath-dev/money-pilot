import os
import re

# 1. Fix BillDetailsScreen
bill_details_path = 'lib/features/bills/screens/bill_details_screen.dart'
if os.path.exists(bill_details_path):
    bill_content = open(bill_details_path).read()
    bill_content = bill_content.replace("import '../../transactions/widgets/transaction_list_item.dart';", "import '../../../core/widgets/transaction_card.dart';")
    bill_content = bill_content.replace("TransactionListItem(", "TransactionCard(")
    bill_content = bill_content.replace("extension.warning", "extension.budgetWarning")
    
    # Comment out AddBillScreen navigation
    bill_content = re.sub(r'(Navigator\.push\([^)]*MaterialPageRoute\([^)]*builder: \([^)]*\)\s*=>\s*const\s+AddBillScreen\([^)]*\)[^)]*\)[^)]*\);)', r'// \1\n      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(\'Add/Edit Bill not available in this version\')));', bill_content)
    open(bill_details_path, 'w').write(bill_content)

# 2. Fix SubscriptionDetailsScreen
sub_details_path = 'lib/features/subscriptions/screens/subscription_details_screen.dart'
if os.path.exists(sub_details_path):
    sub_content = open(sub_details_path).read()
    sub_content = sub_content.replace("import '../../transactions/widgets/transaction_list_item.dart';", "import '../../../core/widgets/transaction_card.dart';")
    sub_content = sub_content.replace("TransactionListItem(", "TransactionCard(")
    sub_content = sub_content.replace("extension.warning", "extension.budgetWarning")
    
    # Comment out AddSubscriptionScreen navigation
    sub_content = re.sub(r'(Navigator\.push\([^)]*MaterialPageRoute\([^)]*builder: \([^)]*\)\s*=>\s*const\s+AddSubscriptionScreen\([^)]*\)[^)]*\)[^)]*\);)', r'// \1\n      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(\'Add/Edit Subscription not available in this version\')));', sub_content)
    open(sub_details_path, 'w').write(sub_content)

print("Bills and Subscriptions Fixed")
