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
    ("import 'business_dashboard_screen.dart'; // for showAddEditClientDialog", "import 'add_edit_client_dialog.dart';"),
    ("import 'business_dashboard_screen.dart'; // for showAddEditProjectDialog", "import 'add_edit_project_dialog.dart';"),
    ("import 'business_dashboard_screen.dart';", "import 'add_edit_client_dialog.dart';\nimport 'add_edit_project_dialog.dart';"),
    ("context.appColors.warning", "context.appColors.budgetWarning"),
    ("p.amount", "p.remainingAmount"),
    ("import '../providers/projects_provider.dart';", "import '../providers/projects_provider.dart';"), # remove duplicate if any
]

files = [
    'lib/features/business/screens/clients_screen.dart',
    'lib/features/business/screens/client_details_screen.dart',
    'lib/features/business/screens/projects_screen.dart',
    'lib/features/business/screens/project_details_screen.dart',
]

for f in files:
    replace_in_file(f, replacements)
    
print("Fixed files.")
