import os

def fix_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Just replace DropdownMenuItem( with DropdownMenuItem<String>(
    # But make sure we don't double replace if some are already DropdownMenuItem<String>(
    
    new_content = content.replace('DropdownMenuItem(', 'DropdownMenuItem<String>(')
    
    if new_content != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        return True
    return False

features_dir = os.path.join('lib', 'features')
changed = 0
for root, dirs, files in os.walk(features_dir):
    for file in files:
        if file.endswith('.dart'):
            if fix_file(os.path.join(root, file)):
                changed += 1

print(f"Fixed {changed} files.")
