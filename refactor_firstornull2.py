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
    
    # Use non-greedy dot to match everything inside where(...) up to .firstOrNull
    content = re.sub(
        r'\.where\((.*?)\)\.firstOrNull',
        r'.firstWhereOrNull(\1)',
        content,
        flags=re.DOTALL
    )
    
    if content != original_content:
        content = add_import(content)
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Updated {filepath}")
