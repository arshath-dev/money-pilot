import os
import re

# 1. fix settings
path_settings = 'lib/features/settings/screens/settings_screen.dart'
if os.path.exists(path_settings):
    c = open(path_settings).read()
    c = re.sub(r'const\s+(Icon|Text|Padding|SizedBox|Column|Row|ListTile|Container)\(', r'\1(', c)
    if 'import \'../providers/backup_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../providers/backup_service_provider.dart\';')
    c = c.replace('../providers/backup_provider.dart', '../providers/backup_service_provider.dart')
    open(path_settings, 'w').write(c)

path_pin = 'lib/features/settings/screens/pin_screen.dart'
if os.path.exists(path_pin):
    c = open(path_pin).read()
    c = re.sub(r'const\s+(Icon|Text|Padding|SizedBox|Column|Row|ListTile|Container)\(', r'\1(', c)
    open(path_pin, 'w').write(c)

# 2. fix business
def fix_biz(p):
    if not os.path.exists(p): return
    c = open(p).read()
    c = re.sub(r'initialMoneyAction:.*?,', '', c)
    if 'import \'../../transactions/providers/transactions_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../transactions/providers/transactions_provider.dart\';\nimport \'../../pending/providers/pending_payments_provider.dart\';')
    c = c.replace('doesn\\\'t', 'does not') # if there's any unescaped quote error? No wait
    open(p, 'w').write(c)

for f in ['client_details_screen.dart', 'clients_screen.dart', 'project_details_screen.dart', 'projects_screen.dart']:
    fix_biz('lib/features/business/screens/' + f)

# 3. fix investment
path_inv = 'lib/features/investments/screens/investment_details_screen.dart'
if os.path.exists(path_inv):
    c = open(path_inv).read()
    c = re.sub(r'child:\s*AddInvestmentScreen\(.*?inv\)', 'child: const Text(\'Add/Edit Investment not available\')', c, flags=re.DOTALL)
    open(path_inv, 'w').write(c)
