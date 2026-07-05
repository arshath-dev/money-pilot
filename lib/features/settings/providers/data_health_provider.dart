import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/data_health_service.dart';
import '../../../data/repositories/providers.dart';

final dataHealthServiceProvider = Provider<DataHealthService>((ref) {
  final db = ref.watch(databaseProvider);
  return DataHealthService(db);
});

final dataHealthProvider = AsyncNotifierProvider<DataHealthNotifier, List<DataHealthItem>>(() {
  return DataHealthNotifier();
});

class DataHealthNotifier extends AsyncNotifier<List<DataHealthItem>> {
  @override
  Future<List<DataHealthItem>> build() async {
    return _runChecks();
  }

  Future<List<DataHealthItem>> _runChecks() async {
    final service = ref.read(dataHealthServiceProvider);
    return await service.runChecks();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _runChecks());
  }
}
