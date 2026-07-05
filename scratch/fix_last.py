import os
import re

# 1. app_router.dart
path = 'lib/core/router/app_router.dart'
c = open(path).read()
c = re.sub(r'initialMoneyAction:.*?,', '', c)
open(path, 'w').write(c)

# 2. investment_details_screen.dart
path = 'lib/features/investments/screens/investment_details_screen.dart'
c = open(path).read()
c = c.replace('investment.assetClass', 'investment.status')
c = re.sub(r'DateFormatter\.formatDate\(\s*investment\.updatedAt\s*\)', 'DateFormatter.formatDate(investment.updatedAt ?? DateTime.now())', c)
c = c.replace('child: AddInvestmentScreen(investmentToEdit: inv),', 'child: const Text(\'Add/Edit Investment not available\'),')
open(path, 'w').write(c)
