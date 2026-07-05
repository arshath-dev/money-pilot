import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/client_model.dart';
import '../../../data/repositories/providers.dart';

final clientsProvider = FutureProvider<List<ClientModel>>((ref) async {
  final repo = ref.watch(clientRepositoryProvider);
  return await repo.getClients();
});
