import os
import re
import subprocess

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    original_content = content

    # 1. Fix the import
    if 'core/theme/app_colors.dart' in content:
        content = re.sub(r"import\s+'[^']+core/theme/app_colors\.dart';", 
                         r"import 'package:finance_manager/core/theme/app_colors_extension.dart';", 
                         content)
    
    # Also ensure app_colors_extension is imported if we are using context.appColors but it's not imported
    if 'AppColors.' in content or 'Colors.white' in content or 'Colors.black' in content or 'Colors.grey' in content:
        if 'app_colors_extension.dart' not in content:
            # add import at the top of other imports
            content = re.sub(r"(import\s+'package:flutter/material\.dart';)", 
                             r"\1\nimport 'package:finance_manager/core/theme/app_colors_extension.dart';", 
                             content, count=1)

    # We only want to replace Colors inside build methods, but as a heuristic, replacing them everywhere
    # and stripping const from the same line might be enough.

    lines = content.split('\n')
    new_lines = []
    changed = False

    for line in lines:
        old_line = line
        
        # Replace AppColors.xyz -> context.appColors.xyz
        line = re.sub(r'AppColors\.([a-zA-Z0-9_]+)', r'context.appColors.\1', line)
        
        # Replace Colors.white etc
        line = re.sub(r'Colors\.white(?:70|54|38)?', r'context.appColors.textPrimary', line)
        line = re.sub(r'Colors\.black(?:87|54|38)?', r'context.appColors.textPrimary', line)
        line = re.sub(r'Colors\.grey(?:\[\d+\])?', r'context.appColors.textSecondary', line)
        
        # If we modified the line and it now has context.appColors, we must remove const that might apply to it
        if line != old_line and 'context.appColors' in line:
            # Naive approach: remove "const " from the line
            line = line.replace('const ', '')
            
        new_lines.append(line)
        
    content = '\n'.join(new_lines)
    
    # 2nd pass: sometimes `const` is on the previous line e.g.:
    # const Padding(
    #    child: Text(..., color: context.appColors.textPrimary)
    # )
    # This is harder to catch. Let's just run it and rely on dart analyzer to find remaining const errors.

    if content != original_content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

def main():
    features_dir = os.path.join('lib', 'features')
    changed_files = 0
    for root, dirs, files in os.walk(features_dir):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                if process_file(filepath):
                    changed_files += 1
                    print(f"Updated: {filepath}")
                    
    print(f"Total files updated: {changed_files}")

if __name__ == '__main__':
    main()
