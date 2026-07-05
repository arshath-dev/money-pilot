import re

filepath = r'lib\features\transactions\screens\add_transaction_screen.dart'

with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

# Fix 1: FormActionType DropdownMenuItem
content = content.replace('return DropdownMenuItem(', 'return DropdownMenuItem<FormActionType>(')

# Fix 2: None and other mapped items that don't have <String>
# All other dropdowns in this file are String based (clients, projects, satisfaction, categories, accounts).
content = content.replace('const DropdownMenuItem(value: null,', 'const DropdownMenuItem<String>(value: null,')
content = content.replace('=> DropdownMenuItem(value:', '=> DropdownMenuItem<String>(value:')
content = content.replace('DropdownMenuItem(value: \'Regret\'', 'DropdownMenuItem<String>(value: \'Regret\'')
content = content.replace('DropdownMenuItem(value: \'Neutral\'', 'DropdownMenuItem<String>(value: \'Neutral\'')
content = content.replace('DropdownMenuItem(value: \'Happy\'', 'DropdownMenuItem<String>(value: \'Happy\'')
content = content.replace('DropdownMenuItem(value: \'Very Happy\'', 'DropdownMenuItem<String>(value: \'Very Happy\'')


with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)
