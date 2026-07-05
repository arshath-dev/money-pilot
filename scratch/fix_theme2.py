import re

files_to_fix = [
    r'lib\features\analytics\screens\monthly_review_screen.dart',
    r'lib\features\analytics\widgets\expense_pie_chart.dart',
    r'lib\features\analytics\widgets\life_area_pie_chart.dart',
    r'lib\features\analytics\widgets\need_want_pie_chart.dart',
    r'lib\features\bills\screens\add_bill_screen.dart',
    r'lib\features\budgets\screens\add_budget_screen.dart',
    r'lib\features\dashboard\screens\dashboard_screen.dart',
    r'lib\features\goals\screens\goals_screen.dart',
    r'lib\features\life_areas\screens\life_areas_screen.dart',
    r'lib\features\recurring\screens\recurring_list_screen.dart',
]

for file in files_to_fix:
    try:
        with open(file, 'r', encoding='utf-8') as f:
            content = f.read()
            
        # Fix shade
        content = re.sub(r'context\.appColors\.textSecondary\.shade\d+', 'context.appColors.border', content)
        content = re.sub(r'context\.appColors\.textSecondary\[\d+\]', 'context.appColors.border', content)
        
        # Remove const from some common widgets that wrap the text
        content = re.sub(r'const (Text\(.*context\.appColors)', r'\1', content)
        content = re.sub(r'const (Center\(.*context\.appColors)', r'\1', content, flags=re.DOTALL)
        content = re.sub(r'const (Padding\(.*context\.appColors)', r'\1', content, flags=re.DOTALL)
        content = re.sub(r'const (SizedBox\(.*context\.appColors)', r'\1', content, flags=re.DOTALL)
        
        # Fix context undefined in goals_screen.dart (it's probably inside a generic function or provider)
        if 'goals_screen.dart' in file:
            content = content.replace('context.appColors.textSecondary', 'Color(0xFF94A3B8)') # hardcode the grey if context is missing
        
        # Let's just do a brute force removal of `const ` if `context.appColors` is anywhere in the next 3 lines
        # Actually a simpler regex for multi-line:
        content = re.sub(r'const\s+([A-Z][a-zA-Z0-9_]*\([^)]*context\.appColors)', r'\1', content, flags=re.DOTALL)

        with open(file, 'w', encoding='utf-8') as f:
            f.write(content)
    except Exception as e:
        print(f"Error processing {file}: {e}")
