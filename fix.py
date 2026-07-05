import re

def fix(path):
    c = open(path).read()
    c = re.sub(r'\\\$\{', r'${', c)
    open(path, 'w').write(c)

fix('lib/features/accounts/screens/accounts_screen.dart')
fix('lib/features/goals/screens/goals_screen.dart')
fix('lib/features/budgets/screens/budgets_screen.dart')
