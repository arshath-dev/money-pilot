import os
import re

path = 'lib/core/router/app_router.dart'
if os.path.exists(path):
    c = open(path).read()
    
    # 1. AccountsScreen route
    c = re.sub(r'GoRoute\(\s*path:\s*\'/accounts\',[\s\S]*?builder: \(context, state\) => const AccountsScreen\(\),\s*\),', '/* AccountsRoute */', c)
    
    # 2. MoreScreen route
    c = re.sub(r'GoRoute\(\s*path:\s*\'/more\',[\s\S]*?builder: \(context, state\) => const MoreScreen\(\),\s*\),', '/* MoreRoute */', c)
    
    # 3. transactionIdToDuplicate and initialMoneyAction in AddTransactionScreen
    # It might look like: transactionIdToDuplicate: state.uri.queryParameters['duplicate'], etc.
    c = re.sub(r'transactionIdToDuplicate:\s*state\.uri\.queryParameters\[\'duplicate\'\],', '', c)
    c = re.sub(r'initialMoneyAction:\s*state\.uri\.queryParameters\[\'action\'\],', '', c)
    
    open(path, 'w').write(c)

print("Fixed app_router")
