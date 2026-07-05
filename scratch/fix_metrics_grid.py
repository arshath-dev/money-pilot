import re

filepath = r'lib/features/wishlist/screens/wishlist_details_screen.dart'
with open(filepath, 'r', encoding='utf-8') as f:
    content = f.read()

replacement = '''  Widget _buildMetricsGrid(BuildContext context, WishlistModel wishlist) {
    return _buildMetricCard(
      context,
      'Estimated Cost',
      CurrencyFormatter.format(wishlist.estimatedCost),
      context.appColors.textPrimary,
    );
  }'''

# find the start and end of _buildMetricsGrid
start_idx = content.find('  Widget _buildMetricsGrid(BuildContext context, WishlistModel wishlist) {')
if start_idx != -1:
    end_idx = content.find('  Widget _buildMetricCard(', start_idx)
    if end_idx != -1:
        new_content = content[:start_idx] + replacement + '\n\n' + content[end_idx:]
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print("Updated wishlist_details_screen.dart")
    else:
        print("Could not find end of _buildMetricsGrid")
else:
    print("Could not find start of _buildMetricsGrid")
