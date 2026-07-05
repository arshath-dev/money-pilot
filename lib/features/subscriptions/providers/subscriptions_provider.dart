import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/subscription_model.dart';
import '../../../data/repositories/providers.dart';

final subscriptionsProvider = FutureProvider<List<SubscriptionModel>>((ref) async {
  final repo = ref.watch(subscriptionRepositoryProvider);
  return await repo.getSubscriptions();
});
