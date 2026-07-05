import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/travel_model.dart';
import '../../../data/repositories/providers.dart';

final travelsStreamProvider = StreamProvider.autoDispose<List<TravelModel>>((ref) async* {
  final repo = ref.watch(travelRepositoryProvider);
  // Ideally, Drift would provide streams, but for this app architecture,
  // we often poll or refresh. If travelRepositoryProvider doesn't have a stream,
  // we just yield the future result. To be responsive, we yield it once.
  // In a real stream repo, this would watch the table.
  yield await repo.getTravels();
});

// Providers for specific tabs
final upcomingTravelsProvider = Provider.autoDispose<List<TravelModel>>((ref) {
  final all = ref.watch(travelsStreamProvider).value ?? [];
  final now = DateTime.now();
  return all.where((t) => t.startDate.isAfter(now) && t.status != 'cancelled' && t.status != 'archived').toList();
});

final activeTravelsProvider = Provider.autoDispose<List<TravelModel>>((ref) {
  final all = ref.watch(travelsStreamProvider).value ?? [];
  final now = DateTime.now();
  return all.where((t) => t.startDate.isBefore(now) && t.endDate.isAfter(now) && t.status != 'cancelled' && t.status != 'archived').toList();
});

final completedTravelsProvider = Provider.autoDispose<List<TravelModel>>((ref) {
  final all = ref.watch(travelsStreamProvider).value ?? [];
  final now = DateTime.now();
  return all.where((t) => (t.endDate.isBefore(now) || t.status == 'completed') && t.status != 'cancelled' && t.status != 'archived').toList();
});

final cancelledTravelsProvider = Provider.autoDispose<List<TravelModel>>((ref) {
  final all = ref.watch(travelsStreamProvider).value ?? [];
  return all.where((t) => t.status == 'cancelled').toList();
});
