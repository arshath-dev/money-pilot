import re
import glob
import os

files = glob.glob('lib/**/*.dart', recursive=True)

import_line = "import 'package:collection/collection.dart';"

def add_import(content):
    if import_line in content:
        return content
    # Find last import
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

    if '.firstOrNull' not in content:
        continue

    original_content = content
    
    # 1. Handle categoriesAsync.value?.where(...).firstOrNull
    content = re.sub(
        r'categoriesAsync\.value\?\.where\(\(c\)\s*=>\s*c\.id\s*==\s*([^)]+)\)\.firstOrNull',
        r'(categoriesAsync.value ?? []).firstWhereOrNull((c) => c.id == \1)',
        content
    )

    # 2. Handle accountsAsync.value?.where(...).firstOrNull
    content = re.sub(
        r'accountsAsync\.value\?\.where\(\(a\)\s*=>\s*a\.id\s*==\s*([^)]+)\)\.firstOrNull',
        r'(accountsAsync.value ?? []).firstWhereOrNull((a) => a.id == \1)',
        content
    )
    
    # 3. Handle dashboard categoriesAsync.value?.where(...).firstOrNull (multiline)
    content = re.sub(
        r'categoriesAsync\.value\s*\n\s*\?\.where\(\(c\)\s*=>\s*c\.id\s*==\s*([^)]+)\)\.firstOrNull',
        r'(categoriesAsync.value ?? []).firstWhereOrNull((c) => c.id == \1)',
        content
    )
    
    # 4. Handle dashboard accountsAsync.value?.where(...).firstOrNull (multiline)
    content = re.sub(
        r'accountsAsync\.value\s*\n\s*\?\.where\(\(a\)\s*=>\s*a\.id\s*==\s*([^)]+)\)\.firstOrNull',
        r'(accountsAsync.value ?? []).firstWhereOrNull((a) => a.id == \1)',
        content
    )

    # 5. Handle any remaining .where(...).firstOrNull
    content = re.sub(
        r'\.where\(([^)]+)\)\.firstOrNull',
        r'.firstWhereOrNull(\1)',
        content
    )
    
    if content != original_content:
        content = add_import(content)
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Updated {filepath}")
