import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../pending/providers/pending_payments_provider.dart';
import '../followups/providers/business_followups_provider.dart';
import '../providers/projects_provider.dart';

enum BusinessAgendaType {
  overdueReceivable,
  dueTodayReceivable,
  overdueFollowup,
  dueTodayFollowup,
  urgentFollowup,
  activeProject,
  projectDeadline,
}

enum BusinessAgendaPriority {
  urgent,
  high,
  today,
  upcoming,
  info,
}

class BusinessAgendaItem {
  final String id;
  final String title;
  final String description;
  final double? amount;
  final DateTime? dueDate;
  final BusinessAgendaType type;
  final BusinessAgendaPriority priority;
  final String route;
  final Map<String, String>? queryParams;

  BusinessAgendaItem({
    required this.id,
    required this.title,
    required this.description,
    this.amount,
    this.dueDate,
    required this.type,
    required this.priority,
    required this.route,
    this.queryParams,
  });
}

final businessAgendaProvider = Provider<AsyncValue<List<BusinessAgendaItem>>>((ref) {
  final pendingAsync = ref.watch(pendingPaymentsProvider);
  final followupsAsync = ref.watch(activeBusinessFollowupsProvider);
  final projectsAsync = ref.watch(projectsProvider);

  // Only the first load shows a spinner; reloads after a save keep the list.
  if (!pendingAsync.hasValue || !followupsAsync.hasValue || !projectsAsync.hasValue) {
    if (pendingAsync.hasError) return AsyncValue.error(pendingAsync.error!, pendingAsync.stackTrace!);
    if (followupsAsync.hasError) return AsyncValue.error(followupsAsync.error!, followupsAsync.stackTrace!);
    if (projectsAsync.hasError) return AsyncValue.error(projectsAsync.error!, projectsAsync.stackTrace!);
    return const AsyncValue.loading();
  }
  
  if (pendingAsync.hasError) return AsyncValue.error(pendingAsync.error!, pendingAsync.stackTrace!);
  if (followupsAsync.hasError) return AsyncValue.error(followupsAsync.error!, followupsAsync.stackTrace!);
  if (projectsAsync.hasError) return AsyncValue.error(projectsAsync.error!, projectsAsync.stackTrace!);

  final List<BusinessAgendaItem> items = [];
  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);

  // 1. Pending Receivables
  final receivables = (pendingAsync.value ?? []).where((p) => 
    p.type == 'receivable' && p.status != 'paid' && p.deletedAt == null && 
    (p.linkedProjectId != null || p.linkedClientId != null)
  ).toList();

  for (final p in receivables) {
    final dueStart = DateTime(p.dueDate.year, p.dueDate.month, p.dueDate.day);
    if (dueStart.isBefore(todayStart)) {
      items.add(BusinessAgendaItem(
        id: 'rec_${p.id}',
        title: p.personOrClient,
        description: 'Overdue Receivable',
        amount: p.remainingAmount ?? p.amount,
        dueDate: p.dueDate,
        type: BusinessAgendaType.overdueReceivable,
        priority: BusinessAgendaPriority.urgent,
        route: '/pending-payments/${p.id}',
      ));
    } else if (dueStart.isAtSameMomentAs(todayStart)) {
      items.add(BusinessAgendaItem(
        id: 'rec_${p.id}',
        title: p.personOrClient,
        description: 'Due Today Receivable',
        amount: p.remainingAmount ?? p.amount,
        dueDate: p.dueDate,
        type: BusinessAgendaType.dueTodayReceivable,
        priority: BusinessAgendaPriority.today,
        route: '/pending-payments/${p.id}',
      ));
    }
  }

  // 2. Follow-ups
  final followups = followupsAsync.value ?? [];
  for (final f in followups) {
    if (f.dueDate != null) {
      final dueStart = DateTime(f.dueDate!.year, f.dueDate!.month, f.dueDate!.day);
      if (dueStart.isBefore(todayStart)) {
        items.add(BusinessAgendaItem(
          id: 'fol_${f.id}',
          title: f.title,
          description: f.description ?? 'Overdue follow-up',
          dueDate: f.dueDate,
          type: BusinessAgendaType.overdueFollowup,
          priority: f.priority == 'urgent' ? BusinessAgendaPriority.urgent : BusinessAgendaPriority.high,
          route: '/business/follow-ups/${f.id}',
        ));
      } else if (dueStart.isAtSameMomentAs(todayStart)) {
        items.add(BusinessAgendaItem(
          id: 'fol_${f.id}',
          title: f.title,
          description: f.description ?? 'Due today follow-up',
          dueDate: f.dueDate,
          type: BusinessAgendaType.dueTodayFollowup,
          priority: BusinessAgendaPriority.today,
          route: '/business/follow-ups/${f.id}',
        ));
      }
    } else if (f.priority == 'urgent') {
      items.add(BusinessAgendaItem(
        id: 'fol_${f.id}',
        title: f.title,
        description: f.description ?? 'Urgent follow-up',
        type: BusinessAgendaType.urgentFollowup,
        priority: BusinessAgendaPriority.urgent,
        route: '/business/follow-ups/${f.id}',
      ));
    }
  }

  // 3. Projects
  final activeProjects = (projectsAsync.value ?? []).where((p) => p.status == 'in_progress' && p.deletedAt == null).toList();
  for (final proj in activeProjects) {
    if (proj.endDate != null) {
      final dueStart = DateTime(proj.endDate!.year, proj.endDate!.month, proj.endDate!.day);
      if (dueStart.isAfter(todayStart) && dueStart.difference(todayStart).inDays <= 7) {
        items.add(BusinessAgendaItem(
          id: 'proj_${proj.id}',
          title: proj.title,
          description: 'Upcoming Deadline',
          amount: proj.budgetAmount,
          dueDate: proj.endDate,
          type: BusinessAgendaType.projectDeadline,
          priority: BusinessAgendaPriority.upcoming,
          route: '/projects/${proj.id}',
        ));
      }
    }
  }

  // Sorting
  items.sort((a, b) {
    int priorityScore(BusinessAgendaItem item) {
      switch (item.priority) {
        case BusinessAgendaPriority.urgent: return 0;
        case BusinessAgendaPriority.high: return 1;
        case BusinessAgendaPriority.today: return 2;
        case BusinessAgendaPriority.upcoming: return 3;
        case BusinessAgendaPriority.info: return 4;
      }
    }
    
    int typeScore(BusinessAgendaItem item) {
      switch (item.type) {
        case BusinessAgendaType.overdueReceivable: return 0;
        case BusinessAgendaType.overdueFollowup: return 1;
        case BusinessAgendaType.dueTodayReceivable: return 2;
        case BusinessAgendaType.dueTodayFollowup: return 3;
        case BusinessAgendaType.urgentFollowup: return 4;
        case BusinessAgendaType.projectDeadline: return 5;
        case BusinessAgendaType.activeProject: return 6;
      }
    }

    final pCmp = priorityScore(a).compareTo(priorityScore(b));
    if (pCmp != 0) return pCmp;
    
    final tCmp = typeScore(a).compareTo(typeScore(b));
    if (tCmp != 0) return tCmp;
    
    if (a.dueDate != null && b.dueDate != null) {
      return a.dueDate!.compareTo(b.dueDate!);
    } else if (a.dueDate != null) {
      return -1;
    } else if (b.dueDate != null) {
      return 1;
    }
    
    return 0;
  });

  return AsyncValue.data(items);
});
