import re
import glob

files = glob.glob('lib/**/*.dart', recursive=True)

import_line = "import 'package:finance_manager/core/utils/safe_list_utils.dart';"
collection_import = "import 'package:collection/collection.dart';"

def add_import(content):
    if import_line in content:
        return content
    lines = content.split('\n')
    last_import_idx = -1
    for i, line in enumerate(lines):
        if line.strip().startswith('import '):
            last_import_idx = i
    if last_import_idx != -1:
        lines.insert(last_import_idx + 1, import_line)
        return '\n'.join(lines)
    return content

for filepath in files:
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    original_content = content
    
    # 1. (categoriesAsync.value ?? []).firstWhereOrNull((c) => c.id == x)
    # 2. accounts.firstWhereOrNull((a) => a.id == x)
    
    # Replace (categoriesAsync.value ?? []).firstWhereOrNull((c) => c.id == x)
    # with safeFirstWhere((categoriesAsync.value ?? []), (c) => c.id == x)
    content = re.sub(
        r'\((.*?)\)\.firstWhereOrNull\((.*?)\)',
        r'safeFirstWhere(\1, \2)',
        content
    )
    
    # Replace accounts.firstWhereOrNull((a) => a.id == x)
    # with safeFirstWhere(accounts, (a) => a.id == x)
    content = re.sub(
        r'([a-zA-Z0-9_]+)\.firstWhereOrNull\((.*?)\)',
        r'safeFirstWhere(\1, \2)',
        content
    )
    
    # Remove collection import
    lines = content.split('\n')
    lines = [line for line in lines if line.strip() != collection_import]
    content = '\n'.join(lines)

    if content != original_content:
        content = add_import(content)
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Updated {filepath}")
