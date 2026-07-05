import os

wishlist_screen = r'''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/theme/app_colors_extension.dart';

final wishlistsProvider = FutureProvider<List<WishlistModel>>((ref) async {
  final repo = ref.watch(wishlistRepositoryProvider);
  return repo.getWishlists();
});

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistsAsync = ref.watch(wishlistsProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      body: wishlistsAsync.when(
        data: (wishlists) {
          if (wishlists.isEmpty) {
            return const Center(child: Text('No wishlist items found.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: wishlists.length,
            itemBuilder: (context, index) {
              final item = wishlists[index];
              final progress = (item.savedAmount / item.estimatedCost).clamp(0.0, 1.0);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: InkWell(
                  onTap: () => context.push('/wishlist/'),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(item.itemName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('?', style: TextStyle(fontSize: 16, color: context.appColors.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Saved: ?', style: TextStyle(color: context.appColors.textSecondary)),
                            Text('%', style: TextStyle(fontWeight: FontWeight.bold, color: context.appColors.primary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: context.appColors.surface,
                            valueColor: AlwaysStoppedAnimation<Color>(context.appColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: ')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add_wishlist'),
        child: const Icon(FluentIcons.add_24_regular),
      ),
    );
  }
}
'''

wishlist_details_screen = r'''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../../data/models/wishlist_model.dart';
import '../../../data/repositories/providers.dart';
import '../../../core/theme/app_colors_extension.dart';

final wishlistDetailsProvider = FutureProvider.family<WishlistModel?, String>((ref, id) async {
  final repo = ref.watch(wishlistRepositoryProvider);
  return repo.getWishlistById(id);
});

class WishlistDetailsScreen extends ConsumerWidget {
  final String id;
  const WishlistDetailsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(wishlistDetailsProvider(id));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist Details'),
      ),
      body: detailsAsync.when(
        data: (item) {
          if (item == null) return const Center(child: Text('Not found'));
          
          final progress = (item.savedAmount / item.estimatedCost).clamp(0.0, 1.0);
          
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.itemName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.appColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Saved Amount', style: TextStyle(color: context.appColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text('?', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Target Amount', style: TextStyle(color: context.appColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text('?', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Progress', style: TextStyle(fontWeight: FontWeight.bold, color: context.appColors.textPrimary)),
                          Text('%', style: TextStyle(fontWeight: FontWeight.bold, color: context.appColors.primary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 12,
                          backgroundColor: context.appColors.background,
                          valueColor: AlwaysStoppedAnimation<Color>(context.appColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: ')),
      ),
    );
  }
}
'''

with open(r'lib\features\wishlist\screens\wishlist_screen.dart', 'w') as f:
    f.write(wishlist_screen)
with open(r'lib\features\wishlist\screens\wishlist_details_screen.dart', 'w') as f:
    f.write(wishlist_details_screen)
print('Done!')
