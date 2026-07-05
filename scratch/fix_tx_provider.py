import os

def replace_in_file(path, replacements):
    if not os.path.exists(path): return
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    for old, new in replacements:
        content = content.replace(old, new)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)

replacements = [
    ("ref.watch(transactionsProvider)", "ref.watch(filteredTransactionsProvider)"),
    ("ref.invalidate(transactionsProvider)", "ref.invalidate(filteredTransactionsProvider)"),
]

files = [
    'lib/features/business/screens/clients_screen.dart',
    'lib/features/business/screens/client_details_screen.dart',
    'lib/features/business/screens/projects_screen.dart',
    'lib/features/business/screens/project_details_screen.dart',
]

for f in files:
    replace_in_file(f, replacements)
    
print("Fixed transactionsProvider to filteredTransactionsProvider.")
