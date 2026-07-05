import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/category_model.dart';
import '../../../core/theme/app_colors_extension.dart';

class CategoryDetailsScreen extends ConsumerWidget {
  final CategoryModel category;
  
  const CategoryDetailsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: context.appColors.primary.withValues(alpha: 0.1),
                child: Icon(Icons.category, size: 48, color: context.appColors.primary),
              ),
            ),
            const SizedBox(height: 32),
            _buildDetailRow(context, 'Type', category.type.toUpperCase()),
            const SizedBox(height: 16),
            _buildDetailRow(context, 'Created', '${category.createdAt.day}/${category.createdAt.month}/${category.createdAt.year}'),
            const SizedBox(height: 32),
            Text(
              'Transactions for ${category.name}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('Transactions list implementation'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: context.appColors.textSecondary, fontSize: 16)),
        Text(value, style: TextStyle(color: context.appColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
