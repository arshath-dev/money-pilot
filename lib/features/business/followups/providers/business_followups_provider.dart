import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/drift_business_followups_repository.dart';
import '../models/business_followup_model.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/repositories/providers.dart';

final businessFollowupsRepositoryProvider = Provider<DriftBusinessFollowupsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftBusinessFollowupsRepository(db);
});

final businessFollowupsProvider = StreamProvider<List<BusinessFollowupModel>>((ref) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchAllFollowups();
});

final activeBusinessFollowupsProvider = StreamProvider<List<BusinessFollowupModel>>((ref) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchActiveFollowups();
});

final todayBusinessFollowupsProvider = StreamProvider<List<BusinessFollowupModel>>((ref) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchTodayFollowups();
});

final overdueBusinessFollowupsProvider = StreamProvider<List<BusinessFollowupModel>>((ref) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchOverdueFollowups();
});

final clientFollowupsProvider = StreamProvider.family<List<BusinessFollowupModel>, String>((ref, clientId) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchFollowupsByClient(clientId);
});

final projectFollowupsProvider = StreamProvider.family<List<BusinessFollowupModel>, String>((ref, projectId) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.watchFollowupsByProject(projectId);
});

final businessFollowupDetailProvider = FutureProvider.family<BusinessFollowupModel?, String>((ref, id) async {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return repo.getFollowupById(id);
});

final businessFollowupServiceProvider = Provider<BusinessFollowupService>((ref) {
  final repo = ref.watch(businessFollowupsRepositoryProvider);
  return BusinessFollowupService(repo, ref);
});

class BusinessFollowupService {
  final DriftBusinessFollowupsRepository _repo;
  final Ref _ref;

  BusinessFollowupService(this._repo, this._ref);

  Future<void> createFollowup(BusinessFollowupModel followup) async {
    final newFollowup = followup.id.isEmpty ? followup.copyWith(id: const Uuid().v4()) : followup;
    await _repo.createFollowup(newFollowup);
  }

  Future<void> updateFollowup(BusinessFollowupModel followup) async {
    await _repo.updateFollowup(followup);
    _ref.invalidate(businessFollowupDetailProvider(followup.id));
  }

  Future<void> markCompleted(String id) async {
    await _repo.markCompleted(id);
    _ref.invalidate(businessFollowupDetailProvider(id));
  }

  Future<void> markCancelled(String id) async {
    await _repo.markCancelled(id);
    _ref.invalidate(businessFollowupDetailProvider(id));
  }

  Future<void> softDeleteFollowup(String id) async {
    await _repo.softDeleteFollowup(id);
    _ref.invalidate(businessFollowupDetailProvider(id));
  }
}
