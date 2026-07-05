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
    
    # 1. Fix missing semicolon after })()
    content = content.replace("})()\n", "})();\n")
    content = content.replace("})() //", "})(); //")
    content = content.replace("})() }", "})(); }")
    content = content.replace("})(),", "})();")
    
    # Wait, some places it might be within a list where a comma is needed. But in `when(data: (accounts) { return (() { ... })(); },` the `when` branches are named parameters. So `data: (accounts) { return (() { ... })(); },` is correct.
    content = re.sub(r'\}\)\(\)\s*\}', r'})();\n}', content)
    
    # 2. Fix multiple returns: 'return return' or 'setStatereturn'
    content = content.replace("return return", "return")
    content = content.replace("setStatereturn", "setState(")
    
    # 3. Add FluentIcons import if missing
    if 'FluentIcons' in content and 'fluentui_system_icons' not in content:
        content = content.replace("import 'package:flutter/material.dart';", "import 'package:flutter/material.dart';\nimport 'package:fluentui_system_icons/fluentui_system_icons.dart';")
    
    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)

for file in files_with_errors:
    fix_file(file)
