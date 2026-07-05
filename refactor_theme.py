import os
import re

def main():
    lib_dir = os.path.join('d:\\', 'development', 'finance_manager', 'lib')
    
    # 1. Update files to replace AppColors with context.appColors
    for root, dirs, files in os.walk(lib_dir):
        for file in files:
            if not file.endswith('.dart'):
                continue
                
            file_path = os.path.join(root, file)
            
            # Skip the theme definition files themselves
            if file_path.endswith('app_theme.dart') or file_path.endswith('app_colors_extension.dart') or file_path.endswith('app_colors.dart'):
                continue
                
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            if 'AppColors.' in content:
                # Add import if missing
                if 'app_colors_extension.dart' not in content:
                    # Try to calculate relative path to core/theme/app_colors_extension.dart
                    # For simplicity, we can just replace the import of app_colors.dart with app_colors_extension.dart
                    content = content.replace("import '../../../core/theme/app_colors.dart';", "import '../../../core/theme/app_colors.dart';\nimport '../../../core/theme/app_colors_extension.dart';")
                    content = content.replace("import '../../core/theme/app_colors.dart';", "import '../../core/theme/app_colors.dart';\nimport '../../core/theme/app_colors_extension.dart';")
                    content = content.replace("import '../core/theme/app_colors.dart';", "import '../core/theme/app_colors.dart';\nimport '../core/theme/app_colors_extension.dart';")
                    content = content.replace("import 'core/theme/app_colors.dart';", "import 'core/theme/app_colors.dart';\nimport 'core/theme/app_colors_extension.dart';")
                
                # Replace AppColors.property with context.appColors.property
                content = re.sub(r'AppColors\.([a-zA-Z0-9_]+)', r'context.appColors.\1', content)
                
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                    
    print("Refactor complete.")

if __name__ == '__main__':
    main()
