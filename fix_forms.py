import os
import re

files_with_errors = [
    'lib/features/investments/screens/investments_screen.dart',
    'lib/features/investments/screens/add_investment_screen.dart',
    'lib/features/pending/screens/add_pending_payment_screen.dart',
    'lib/features/pending/screens/pending_payments_screen.dart',
    'lib/features/subscriptions/screens/add_subscription_screen.dart',
    'lib/features/subscriptions/screens/subscriptions_screen.dart',
    'lib/features/wishlist/screens/add_wishlist_screen.dart',
    'lib/features/wishlist/screens/wishlist_screen.dart',
    'lib/features/bills/screens/add_bill_screen.dart',
    'lib/features/bills/screens/bills_screen.dart',
    'lib/features/goals/screens/goals_screen.dart',
    'lib/features/goals/screens/goal_details_screen.dart',
]

def fix_file(file):
    if not os.path.exists(file): return
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Fix missing return before (() {
    content = re.sub(r'(?<!return )(\(\(\) \{)', r'return \1', content)
    
    # Fix missing import for SearchablePicker
    if 'SearchablePicker' in content and 'searchable_picker.dart' not in content:
        content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport '../../../core/widgets/searchable_picker.dart';")
        
    # Fix colors identifier missing
    content = re.sub(r'colors\.(textPrimary|textSecondary)', r'context.appColors.\1', content)
    content = re.sub(r'colors\.(primary|background)', r'context.appColors.\1', content)

    # Fix bad variable copying for _selectedAccountId to _selectedCategoryId etc
    if 'categoriesAsync.when' in content or 'Select Category' in content:
        content = content.replace("categories.where((a) => a.id == _selectedAccountId)", "categories.where((c) => c.id == _selectedCategoryId)")
        content = content.replace("setState(() => _selectedAccountId = val)", "setState(() => _selectedCategoryId = val)")

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

for file in files_with_errors:
    fix_file(file)

print('Fixed missing returns, imports, and variables')
