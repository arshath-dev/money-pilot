import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors_extension.dart';
import '../providers/travel_providers.dart';

class TravelListScreen extends ConsumerWidget {
  const TravelListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.surface,
          elevation: 0,
          title: Text('Travels', style: TextStyle(color: colors.textPrimary)),
          actions: [
            IconButton(
              icon: Icon(FluentIcons.add_24_regular, color: colors.primary),
              onPressed: () => context.push('/travel/add'),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: colors.primary,
            unselectedLabelColor: colors.textSecondary,
            indicatorColor: colors.primary,
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _TravelTabContent(provider: 'upcoming'),
            _TravelTabContent(provider: 'active'),
            _TravelTabContent(provider: 'completed'),
            _TravelTabContent(provider: 'cancelled'),
          ],
        ),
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
