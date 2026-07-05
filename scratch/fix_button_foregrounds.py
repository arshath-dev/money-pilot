import os
import re

features_dir = os.path.join('lib', 'features')
changed = 0

pattern = re.compile(r'(backgroundColor:\s*context\.appColors\.(?:primary|income|expense).*?)(?:foregroundColor:\s*context\.appColors\.textPrimary)', re.DOTALL)

for root, dirs, files in os.walk(features_dir):
    for file in files:
        if file.endswith('.dart'):
            filepath = os.path.join(root, file)
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()

            # First handle multiline where background is before foreground
            new_content = re.sub(
                r'(backgroundColor:\s*context\.appColors\.(?:primary|income|expense|accent)[^,]*,\s*)foregroundColor:\s*context\.appColors\.textPrimary',
                r'\1foregroundColor: Colors.white',
                content
            )
            
            # Second handle multiline where foreground is before background
            new_content = re.sub(
                r'(foregroundColor:\s*)context\.appColors\.textPrimary([^}]*backgroundColor:\s*context\.appColors\.(?:primary|income|expense|accent))',
                r'\1Colors.white\2',
                new_content
            )

            # Let's also check anywhere we use context.appColors.textPrimary inside a TextStyle where the button has primary/income background.
            # But the regex above is safe.
            
            if new_content != content:
                with open(filepath, 'w', encoding='utf-8') as f:
                    f.write(new_content)
                changed += 1
                print(f"Fixed button colors in {filepath}")

print(f"Fixed {changed} files.")
