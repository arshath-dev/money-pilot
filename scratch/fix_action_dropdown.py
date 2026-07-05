import re

filepath = r'lib/features/transactions/screens/add_transaction_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

replacement = '''  Widget _buildActionDropdown() {
    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<FormActionType>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => ActionPickerBottomSheet(initialSelection: _selectedAction),
        );
        if (result != null && result != _selectedAction) {
          setState(() {
            _selectedAction = result;
            _selectedCategoryId = null;
            _selectedToAccountId = null;
            _selectedInvestmentId = null;
            _selectedLifeArea = null;
            _selectedNeedWant = null;
            _selectedSatisfaction = null;
            _selectedSpendingNature = null;
            _selectedClientId = null;
            _selectedProjectId = null;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.appColors.border),
        ),
        child: Row(
          children: [
            Icon(FluentIcons.flash_24_regular, color: context.appColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What are you adding?',
                    style: TextStyle(
                      color: context.appColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedAction.displayName,
                    style: TextStyle(
                      color: context.appColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(FluentIcons.chevron_down_24_regular, color: context.appColors.textSecondary),
          ],
        ),
      ),
    );
  }'''

start_idx = content.find('  Widget _buildActionDropdown() {')
if start_idx != -1:
    end_idx = content.find('  Widget _buildRedirectCard() {', start_idx)
    if end_idx != -1:
        new_content = content[:start_idx] + replacement + '\n\n' + content[end_idx:]
        
        # Also inject import
        import_stmt = "import '../widgets/action_picker_bottom_sheet.dart';\n"
        if import_stmt not in new_content:
            new_content = new_content.replace(
                "import '../../../core/constants/need_want.dart';",
                "import '../../../core/constants/need_want.dart';\nimport '../widgets/action_picker_bottom_sheet.dart';"
            )
            
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print("Updated add_transaction_screen.dart")
    else:
        print("Could not find end of _buildActionDropdown")
else:
    print("Could not find start of _buildActionDropdown")
