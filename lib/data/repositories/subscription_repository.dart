import '../models/subscription_model.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionModel>> getSubscriptions();
  Future<SubscriptionModel?> getSubscriptionById(String id);
  Future<void> insertSubscription(SubscriptionModel item);
  Future<void> updateSubscription(SubscriptionModel item);
  Future<void> deleteSubscription(String id);
}
