import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/bill_model.dart';
import '../../../data/repositories/providers.dart';

final billsProvider = FutureProvider<List<BillModel>>((ref) async {
  final repo = ref.watch(billRepositoryProvider);
  return await repo.getBills();
});
