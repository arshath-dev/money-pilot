import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/life_area_model.dart';
import '../../../data/repositories/providers.dart';

final lifeAreasProvider = FutureProvider<List<LifeAreaModel>>((ref) async {
  final repo = ref.watch(lifeAreaRepositoryProvider);
  return repo.getAllLifeAreas();
});
