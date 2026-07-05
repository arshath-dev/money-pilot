import os
import re

path = 'lib/features/investments/screens/investment_details_screen.dart'
c = open(path).read()
c = c.replace('DateFormatter.formatTransactionDate(investment.updatedAt)', 'DateFormatter.formatTransactionDate(investment.updatedAt ?? DateTime.now())')
c = re.sub(r'child:\s*AddInvestmentScreen\(.*?inv\)', 'child: const Text(\'Add/Edit Investment not available\')', c)
open(path, 'w').write(c)
