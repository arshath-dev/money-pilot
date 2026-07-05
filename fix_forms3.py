import os

def replace_in_file(path, old, new):
    if not os.path.exists(path): return
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    content = content.replace(old, new)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

# Fix bills_screen.dart
replace_in_file('lib/features/bills/screens/bills_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/bills/screens/bills_screen.dart', '_selectedAccountId', 'selectedAccountId')

# Fix goals_screen.dart
replace_in_file('lib/features/goals/screens/goals_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/goals/screens/goals_screen.dart', '_selectedAccountId', 'selectedAccountId')
# goals_screen setState issue
replace_in_file('lib/features/goals/screens/goals_screen.dart', 'setState(() =>', 'stateSetter(() =>')
replace_in_file('lib/features/goals/screens/goals_screen.dart', 'builder: (context, setState)', 'builder: (context, stateSetter)')

# Fix goal_details_screen.dart
replace_in_file('lib/features/goals/screens/goal_details_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/goals/screens/goal_details_screen.dart', '_selectedAccountId', 'selectedAccountId')
replace_in_file('lib/features/goals/screens/goal_details_screen.dart', 'setState(() =>', 'stateSetter(() =>')
replace_in_file('lib/features/goals/screens/goal_details_screen.dart', 'builder: (context, setState)', 'builder: (context, stateSetter)')

# Fix investments_screen.dart
# The errors there are: _selectedAccountId used instead of selectedAccountId? No, investments_screen has its own state? Wait, let's look at investments_screen.dart errors.
# 'Undefined name _selectedAccountId' at 234, 314, 396. It should be selectedAccountId? Let's check.
replace_in_file('lib/features/investments/screens/investments_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/investments/screens/investments_screen.dart', '_selectedAccountId', 'selectedAccountId')
replace_in_file('lib/features/investments/screens/investments_screen.dart', '_selectedCategoryId', 'selectedCategoryId')

# Fix subscriptions_screen.dart
replace_in_file('lib/features/subscriptions/screens/subscriptions_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/subscriptions/screens/subscriptions_screen.dart', '_selectedAccountId', 'selectedAccountId')

# Fix add_subscription_screen.dart
replace_in_file('lib/features/subscriptions/screens/add_subscription_screen.dart', 'return (() {', '(() {')

# Fix wishlist_screen.dart
replace_in_file('lib/features/wishlist/screens/wishlist_screen.dart', 'return (() {', '(() {')

# Fix add_wishlist_screen.dart
replace_in_file('lib/features/wishlist/screens/add_wishlist_screen.dart', 'return (() {', '(() {')
replace_in_file('lib/features/wishlist/screens/add_wishlist_screen.dart', '_selectedAccountId', '_selectedCategoryId')

print("Applied fixes")
