import os
import re

lib_dir = r"d:\development\finance_manager\lib"

def refactor_file(path):
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()

    if 'ScaffoldMessenger.of(context).showSnackBar' not in content:
        return False

    # Add import if missing
    import_stmt = "import 'package:finance_manager/core/widgets/app_feedback.dart';"
    if 'app_feedback.dart' not in content:
        imports = re.findall(r'^import .*;', content, re.MULTILINE)
        if imports:
            last_import = imports[-1]
            content = content.replace(last_import, last_import + "\n" + import_stmt, 1)

    # Replacements based on patterns
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*(const\s+)?Text\('Error: \$e'\)[^)]*\)\s*\);",
        r"AppFeedback.error(context, title: 'Action failed', message: e.toString());",
        content,
        flags=re.DOTALL
    )
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*(const\s+)?Text\('Failed to [^:]*: \$e'\)[^)]*\)\s*\);",
        r"AppFeedback.error(context, title: 'Action failed', message: e.toString());",
        content,
        flags=re.DOTALL
    )
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*(const\s+)?SnackBar\(\s*content:\s*(const\s+)?Text\('Please ([^']+)'\)[^)]*\)\s*\);",
        r"AppFeedback.error(context, title: 'Invalid input', message: 'Please \3.');",
        content,
        flags=re.DOTALL
    )
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*(const\s+)?Text\('Please ([^']+)'\)[^)]*\)\s*\);",
        r"AppFeedback.error(context, title: 'Invalid input', message: 'Please \2.');",
        content,
        flags=re.DOTALL
    )

    replacements = {
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cash audit completed!')));": "AppFeedback.success(context, title: 'Cash audit saved', message: 'Your cash balance check was recorded.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Account deleted'), backgroundColor: context.appColors.income));": "AppFeedback.success(context, title: 'Account removed', message: 'The account was removed and balances were recalculated.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Account archived'), backgroundColor: context.appColors.income));": "AppFeedback.success(context, title: 'Account archived', message: 'This account was archived because it has transaction history.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No data group selected.')));": "AppFeedback.warning(context, title: 'Action required', message: 'Please select at least one data group to clear.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data cleared successfully.')));": "AppFeedback.success(context, title: 'Data cleared', message: 'Selected data was cleared successfully.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to clear data: $e')));": "AppFeedback.error(context, title: 'Clear failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Full reset completed.')));": "AppFeedback.success(context, title: 'Full reset complete', message: 'MoneyPilot was reset and default settings were recreated.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recalculating balances...')));": "// AppFeedback.info(context, title: 'Recalculating', message: 'Updating balances...');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Balances recalculated successfully!')));": "AppFeedback.success(context, title: 'Balances recalculated', message: 'All account balances now match your transaction history.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to recalculate: $e')));": "AppFeedback.error(context, title: 'Recalculation failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Issue review is currently view-only. Check transactions to fix manually.')));": "AppFeedback.info(context, title: 'View Only', message: 'Issue review is currently view-only. Check transactions to fix manually.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Confirmation word did not match.'), backgroundColor: colors.expense));": "AppFeedback.error(context, title: 'Action failed', message: 'Confirmation word did not match.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PINs do not match. Try again.'), backgroundColor: Colors.red));": "AppFeedback.error(context, title: 'Invalid PIN', message: 'The PINs you entered do not match. Try again.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.red));": "AppFeedback.error(context, title: 'Invalid PIN', message: 'The PIN you entered is incorrect.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('CSV Export failed: $e'), backgroundColor: Colors.red));": "AppFeedback.error(context, title: 'Export failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account balances successfully recalculated.'), backgroundColor: Colors.green));": "AppFeedback.success(context, title: 'Balances recalculated', message: 'All account balances now match your transaction history.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Recalculation failed: $e'), backgroundColor: Colors.red));": "AppFeedback.error(context, title: 'Recalculation failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Booking saved successfully'), backgroundColor: context.appColors.income));": "AppFeedback.success(context, title: 'Booking added', message: 'Your travel booking has been recorded.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save booking: $e'), backgroundColor: context.appColors.expense));": "AppFeedback.error(context, title: 'Save failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Travel saved successfully'), backgroundColor: context.appColors.income));": "AppFeedback.success(context, title: 'Travel added', message: 'Your trip has been planned.');",
        "ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save travel: $e'), backgroundColor: context.appColors.expense));": "AppFeedback.error(context, title: 'Save failed', message: e.toString());",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking marked as paid')));": "AppFeedback.success(context, title: 'Booking paid', message: 'Payment was recorded successfully.');",
        "ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot edit an archived wishlist item.')));": "AppFeedback.warning(context, title: 'Action blocked', message: 'Cannot edit an archived wishlist item.');",
    }
    
    for old_str, new_str in replacements.items():
        content = content.replace(old_str, new_str)
        
    # Catch any remaining ones as info
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*SnackBar\(\s*content:\s*(const\s+)?Text\('([^']+)'\)[^)]*\)\s*\);",
        r"AppFeedback.info(context, title: 'Info', message: '\2');",
        content,
        flags=re.DOTALL
    )
    
    content = re.sub(
        r"ScaffoldMessenger\.of\(context\)\.showSnackBar\(\s*const\s+SnackBar\(\s*content:\s*(const\s+)?Text\('([^']+)'\)[^)]*\)\s*\);",
        r"AppFeedback.info(context, title: 'Info', message: '\2');",
        content,
        flags=re.DOTALL
    )

    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    return True

changed = 0
for root, dirs, files in os.walk(lib_dir):
    for file in files:
        if file.endswith('.dart'):
            if refactor_file(os.path.join(root, file)):
                changed += 1

print(f"Refactored {changed} files.")
