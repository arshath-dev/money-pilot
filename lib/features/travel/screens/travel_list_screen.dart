import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/travel_providers.dart';

class TravelListScreen extends ConsumerStatefulWidget {
  const TravelListScreen({super.key});

  @override
  ConsumerState<TravelListScreen> createState() => _TravelListScreenState();
}

class _TravelListScreenState extends ConsumerState<TravelListScreen> {
  int _selectedIndex = 0;
  final List<String> _tabs = ['Upcoming', 'Active', 'Completed', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        elevation: 0,
        title: Text('Travels', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(FluentIcons.add_24_regular, color: colors.primary),
            onPressed: () => context.push('/travel/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: colors.surface,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: List.generate(_tabs.length, (index) {
                  final isSelected = _selectedIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedIndex = index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? colors.primary : colors.background,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected ? colors.primary : colors.border,
                            width: 1,
                          ),
                          boxShadow: isSelected ? [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            )
                          ] : [],
                        ),
                        child: Text(
                          _tabs[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : colors.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(
            child: _TravelTabContent(provider: _tabs[_selectedIndex].toLowerCase()),
          ),
        ],
      ),
    );
  }
}

class _TravelTabContent extends ConsumerWidget {
  final String provider;
  const _TravelTabContent({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    
    final asyncValue = ref.watch(travelsStreamProvider);
    return asyncValue.when(
      skipLoadingOnReload: true,
      data: (_) {
        final list = provider == 'upcoming' ? ref.watch(upcomingTravelsProvider)
          : provider == 'active' ? ref.watch(activeTravelsProvider)
          : provider == 'completed' ? ref.watch(completedTravelsProvider)
          : ref.watch(cancelledTravelsProvider);
          
        if (list.isEmpty) {
          return Center(
            child: Text('No travels found.', style: TextStyle(color: colors.textSecondary)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final travel = list[index];
            final fDate = DateFormat('MMM d, yyyy');
            return Card(
              color: colors.surface,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                onTap: () => context.push('/travel/details/${travel.id}'),
                title: Text(travel.title, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
                subtitle: Text('${travel.destination} • ${fDate.format(travel.startDate)}', style: TextStyle(color: colors.textSecondary)),
                trailing: Icon(FluentIcons.chevron_right_24_regular, color: colors.textSecondary),
              ),
            );
          },
        );
      },
      loading: () => Center(child: CircularProgressIndicator(color: colors.primary)),
      error: (e, st) => Center(child: Text('Error loading travels', style: TextStyle(color: colors.expense))),
    );
  }
}
