import os
import re

# 1. analytics
path = 'lib/features/analytics/widgets/life_area_pie_chart.dart'
if os.path.exists(path):
    c = open(path).read()
    if 'import \'../../../data/repositories/providers.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../../data/repositories/providers.dart\';\nimport \'../../dashboard/providers/dashboard_provider.dart\';')
    # Actually, lifeAreaProvider might be in dashboard_provider or life_area_provider
    c = c.replace('ref.watch(lifeAreaProvider)', 'ref.watch(lifeAreaRepositoryProvider).getLifeAreas()')
    open(path, 'w').write(c)

path = 'lib/features/analytics/widgets/need_want_pie_chart.dart'
if os.path.exists(path):
    c = open(path).read()
    if 'import \'../../dashboard/providers/dashboard_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../dashboard/providers/dashboard_provider.dart\';')
    c = c.replace('ref.watch(needWantProvider', 'ref.watch(dashboardNeedWantProvider')
    open(path, 'w').write(c)

# 2. business
path = 'lib/features/business/screens/add_edit_client_dialog.dart'
if os.path.exists(path):
    c = open(path).read()
    c = c.replace('insertClient', 'addClient')
    open(path, 'w').write(c)

def fix_business_screen(p):
    if not os.path.exists(p): return
    c = open(p).read()
    if 'import \'../../transactions/providers/transactions_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../transactions/providers/transactions_provider.dart\';\nimport \'../../pending/providers/pending_payments_provider.dart\';')
    if 'import \'../../dashboard/providers/dashboard_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../dashboard/providers/dashboard_provider.dart\';')
    c = re.sub(r'initialMoneyAction:.*?,', '', c)
    open(p, 'w').write(c)

fix_business_screen('lib/features/business/screens/business_dashboard_screen.dart')
fix_business_screen('lib/features/business/screens/client_details_screen.dart')
fix_business_screen('lib/features/business/screens/clients_screen.dart')
fix_business_screen('lib/features/business/screens/project_details_screen.dart')
fix_business_screen('lib/features/business/screens/projects_screen.dart')

# 3. settings
path = 'lib/features/settings/screens/pin_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = re.sub(r'const\s+(Icon|Text|Padding|SizedBox|Column|Row|ListTile|Container)\(', r'\1(', c)
    open(path, 'w').write(c)

path = 'lib/features/settings/screens/settings_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = re.sub(r'const\s+(Icon|Text|Padding|SizedBox|Column|Row|ListTile|Container)\(', r'\1(', c)
    open(path, 'w').write(c)

# 4. travel
path = 'lib/features/travel/screens/add_travel_booking_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    if 'import \'../../dashboard/providers/dashboard_provider.dart\';' not in c:
        c = c.replace('import \'package:flutter_riverpod/flutter_riverpod.dart\';', 'import \'package:flutter_riverpod/flutter_riverpod.dart\';\nimport \'../../dashboard/providers/dashboard_provider.dart\';')
    c = re.sub(r'color:.*?,', '', c) # remove color param from AmountInput replaced to TextFormField
    open(path, 'w').write(c)

path = 'lib/features/travel/screens/add_travel_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = re.sub(r'color:.*?,', '', c)
    open(path, 'w').write(c)

path = 'lib/features/travel/screens/travel_list_screen.dart'
if os.path.exists(path):
    c = open(path).read()
    c = c.replace('context.appColors.error', 'context.appColors.expense')
    open(path, 'w').write(c)
    
print("Fixed final issues")
