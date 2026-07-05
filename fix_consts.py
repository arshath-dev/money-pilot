import os
import re

files = [
    r'lib\features\settings\screens\settings_screen.dart',
    r'lib\features\more\screens\more_screen.dart',
    r'lib\features\settings\screens\pin_screen.dart',
    r'lib\features\dashboard\screens\dashboard_screen.dart'
]

for file in files:
    if os.path.exists(file):
        with open(file, 'r') as f:
            content = f.read()
        
        # Remove const from some lists or widgets that might not be const anymore
        content = content.replace('const [', '[')
        content = content.replace('const SizedBox', 'SizedBox')
        content = content.replace('const Text', 'Text')
        content = content.replace('const Icon', 'Icon')
        content = content.replace('const EdgeInsets', 'EdgeInsets')
        
        with open(file, 'w') as f:
            f.write(content)

print('Removed const keywords.')
