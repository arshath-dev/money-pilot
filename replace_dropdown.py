import os
import re

def rewrite_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Determine if it's for accounts or categories based on the text.
    # We look for a pattern like:
    # return DropdownButtonFormField<String>(
    #   value: accounts.any((a) => a.id == _selectedAccountId) ? _selectedAccountId : null,
    # ...
    # items: accounts.map(...)
    
    # Let's find DropdownButtonFormField and replace it.
    # Since regex can be tricky with multiline, we can write a simple state machine.

    lines = content.split('\n')
    new_lines = []
    
    in_dropdown = False
    dropdown_buffer = []
    
    needs_import = False
    import_path = "import '../../../core/widgets/searchable_picker.dart';"
    if 'details_screen.dart' in filepath: # adjust import path if needed
        depth = len(filepath.split('/')) - 2
        import_path = "import '" + "../" * depth + "core/widgets/searchable_picker.dart';"
        
    for i, line in enumerate(lines):
        if 'DropdownButtonFormField<String>' in line:
            in_dropdown = True
            dropdown_buffer = [line]
        elif in_dropdown:
            dropdown_buffer.append(line)
            if line.strip().endswith(');') and not line.strip().startswith('items'):
                # Heuristic: the end of DropdownButtonFormField is a line ending with `);`
                # Let's verify by bracket matching.
                pass
            
            # Simple bracket matching
            full_text = '\n'.join(dropdown_buffer)
            open_count = full_text.count('(')
            close_count = full_text.count(')')
            if open_count == close_count:
                in_dropdown = False
                needs_import = True
                
                # Analyze the buffer to find label, selected value variable, items source
                # e.g., accounts.map
                is_account = 'accounts' in full_text
                is_category = 'categories' in full_text
                
                if 'labelText:' in full_text:
                    label_match = re.search(r"labelText:\s*'([^']+)'", full_text)
                    label = label_match.group(1) if label_match else 'Select'
                else:
                    label = 'Select'
                
                selected_val_var = '_selectedAccountId'
                if '_categoryId' in full_text:
                    selected_val_var = '_categoryId'
                elif '_selectedCategoryId' in full_text:
                    selected_val_var = '_selectedCategoryId'
                
                list_name = 'accounts' if is_account else 'categories'
                
                # Identify color var
                colors_var = 'colors'
                if 'context.appColors' not in content:
                    pass # usually context.appColors is colors
                
                replacement = f"""                  (() {{
                    final selectedItem = {list_name}.where((a) => a.id == {selected_val_var}).firstOrNull;
                    return InkWell(
                      onTap: () {{
                        showSearchablePicker<String>(
                          context: context,
                          title: 'Select {label}',
                          items: {list_name}.map((a) => SearchablePickerItem(value: a.id, label: a.name)).toList(),
                        ).then((val) {{
                          if (val != null) setState(() => {selected_val_var} = val);
                        }});
                      }},
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: '{label}',
                          prefixIcon: Icon(FluentIcons.{"wallet" if is_account else "folder"}_24_regular, color: {colors_var}.textSecondary),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(
                          selectedItem?.name ?? 'Select {label}',
                          style: TextStyle(color: selectedItem != null ? {colors_var}.textPrimary : {colors_var}.textSecondary),
                        ),
                      ),
                    );
                  }})()"""
                
                # The replacement above is an IIFE to allow final variable. 
                # Let's adjust it so it perfectly fits.
                new_lines.extend(replacement.split('\n'))
        else:
            new_lines.append(line)
            
    if needs_import and 'searchable_picker.dart' not in content:
        # insert import after last import
        last_import = 0
        for i, line in enumerate(new_lines):
            if line.startswith('import '):
                last_import = i
        new_lines.insert(last_import + 1, "import '../../../core/widgets/searchable_picker.dart';")
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write('\n'.join(new_lines))
        
if __name__ == "__main__":
    files_to_fix = [
        "lib/features/pending/screens/add_pending_payment_screen.dart",
        "lib/features/pending/screens/pending_payments_screen.dart",
        "lib/features/subscriptions/screens/add_subscription_screen.dart",
        "lib/features/subscriptions/screens/subscriptions_screen.dart",
        "lib/features/bills/screens/add_bill_screen.dart",
        "lib/features/bills/screens/bills_screen.dart",
        "lib/features/goals/screens/goals_screen.dart",
        "lib/features/goals/screens/goal_details_screen.dart",
        "lib/features/wishlist/screens/add_wishlist_screen.dart",
        "lib/features/wishlist/screens/wishlist_screen.dart",
        "lib/features/investments/screens/add_investment_screen.dart",
        "lib/features/investments/screens/investments_screen.dart",
    ]
    for f in files_to_fix:
        if os.path.exists(f):
            rewrite_file(f)
            print(f"Fixed {f}")
        else:
            print(f"Not found: {f}")
