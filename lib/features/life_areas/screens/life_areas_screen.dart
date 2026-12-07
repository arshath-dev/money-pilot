import 'package:flutter/material.dart';
import '../../../core/widgets/app_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_manager/core/theme/app_colors_extension.dart';
import '../providers/life_areas_provider.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../core/utils/color_mapper.dart';
import '../../../data/models/life_area_model.dart';
import '../../../data/repositories/providers.dart';
import 'package:uuid/uuid.dart';

class LifeAreasScreen extends ConsumerWidget {
  const LifeAreasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lifeAreasAsync = ref.watch(lifeAreasProvider);

    return Scaffold(
      backgroundColor: context.appColors.background,
      appBar: AppBar(
        title: Text('Life Areas', style: TextStyle(color: context.appColors.textPrimary)),
        backgroundColor: context.appColors.surface,
        iconTheme: IconThemeData(color: context.appColors.textPrimary),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddLifeAreaDialog(context, ref);
        },
        backgroundColor: context.appColors.primary,
        child: Icon(Icons.add, color: context.appColors.textPrimary),
      ),
      body: lifeAreasAsync.when(
        skipLoadingOnReload: true,
        data: (areas) {
          if (areas.isEmpty) {
            return Center(
              child: Text(
                'No life areas found.',
                style: TextStyle(color: context.appColors.textPrimary),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: areas.length,
            itemBuilder: (context, index) {
              final area = areas[index];
              return Card(
                color: context.appColors.surface,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: ColorMapper.getColor(area.color).withValues(alpha: 0.2),
                    child: Icon(IconMapper.getIcon(area.icon), color: ColorMapper.getColor(area.color)),
                  ),
                  title: Text(area.name, style: TextStyle(color: context.appColors.textPrimary, fontWeight: FontWeight.bold)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: context.appColors.surface,
                          title: Text('Delete Life Area?', style: TextStyle(color: context.appColors.textPrimary)),
                          content: Text('Are you sure you want to delete this life area?', style: TextStyle(color: context.appColors.textPrimary)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text('Cancel', style: TextStyle(color: context.appColors.textPrimary)),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await ref.read(lifeAreaRepositoryProvider).deleteLifeArea(area.id);
                        ref.invalidate(lifeAreasProvider);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Padding(padding: EdgeInsets.all(20), child: SkeletonList(rows: 4)),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  void _showAddLifeAreaDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.appColors.surface,
        title: Text('Add Life Area', style: TextStyle(color: context.appColors.textPrimary)),
        content: TextField(
          controller: nameController,
          style: TextStyle(color: context.appColors.textPrimary),
          decoration: InputDecoration(
            labelText: 'Name',
            labelStyle: TextStyle(color: context.appColors.textPrimary),
            filled: true,
            fillColor: context.appColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: context.appColors.textPrimary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                final newArea = LifeAreaModel(
                  id: const Uuid().v4(),
                  name: name,
                  icon: 'star_regular',
                  color: '#FF4B4B',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await ref.read(lifeAreaRepositoryProvider).insertLifeArea(newArea);
                ref.invalidate(lifeAreasProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: context.appColors.primary),
            child: Text('Save', style: TextStyle(color: context.appColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
