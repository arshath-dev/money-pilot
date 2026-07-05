import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/project_model.dart';
import '../../../data/repositories/providers.dart';

final projectsProvider = FutureProvider<List<ProjectModel>>((ref) async {
  final repo = ref.watch(projectRepositoryProvider);
  return await repo.getProjects();
});
