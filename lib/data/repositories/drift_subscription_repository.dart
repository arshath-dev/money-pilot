import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/subscription_model.dart';
import 'subscription_repository.dart';

class DriftSubscriptionRepository implements SubscriptionRepository {
  final AppDatabase _db;

  DriftSubscriptionRepository(this._db);

  @override
  Future<List<SubscriptionModel>> getSubscriptions() async {
    final query = _db.select(_db.subscriptions)..where((t) => t.deletedAt.isNull());
    final results = await query.get();
    return results.map(_mapToModel).toList();
  }

  @override
  Future<SubscriptionModel?> getSubscriptionById(String id) async {
    final query = _db.select(_db.subscriptions)..where((t) => t.id.equals(id));
    final result = await query.getSingleOrNull();
    return result != null ? _mapToModel(result) : null;
  }

  @override
  Future<void> insertSubscription(SubscriptionModel item) async {
    await _db.into(_db.subscriptions).insert(SubscriptionsCompanion.insert(
      id: item.id,
      name: item.name,
      amount: item.amount,
      billingCycle: item.billingCycle,
      nextRenewalDate: item.nextRenewalDate,
      status: Value(item.status),
      note: Value(item.note),
      accountId: item.accountId,
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt ?? item.createdAt),
      categoryId: Value(item.categoryId),
      lifeArea: Value(item.lifeArea),
      needWantType: Value(item.needWantType),
      startDate: Value(item.startDate),
      cancelledDate: Value(item.cancelledDate),
    ));
  }

  @override
  Future<void> updateSubscription(SubscriptionModel item) async {
    await _db.update(_db.subscriptions).replace(SubscriptionsCompanion(
      id: Value(item.id),
      name: Value(item.name),
      amount: Value(item.amount),
      billingCycle: Value(item.billingCycle),
      nextRenewalDate: Value(item.nextRenewalDate),
      status: Value(item.status),
      note: Value(item.note),
      accountId: Value(item.accountId),
      createdAt: Value(item.createdAt),
      updatedAt: Value(item.updatedAt ?? DateTime.now()),
      deletedAt: Value(item.deletedAt),
      categoryId: Value(item.categoryId),
      lifeArea: Value(item.lifeArea),
      needWantType: Value(item.needWantType),
      startDate: Value(item.startDate),
      cancelledDate: Value(item.cancelledDate),
    ));
  }

  @override
  Future<void> deleteSubscription(String id) async {
    await (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(deletedAt: Value(DateTime.now())),
    );
  }

  SubscriptionModel _mapToModel(Subscription result) {
    return SubscriptionModel(
      id: result.id,
      name: result.name,
      amount: result.amount,
      nextRenewalDate: result.nextRenewalDate,
      status: result.status,
      billingCycle: result.billingCycle,
      note: result.note,
      accountId: result.accountId,
      createdAt: result.createdAt,
      updatedAt: result.updatedAt,
      deletedAt: result.deletedAt,
      categoryId: result.categoryId,
      lifeArea: result.lifeArea,
      needWantType: result.needWantType,
      startDate: result.startDate,
      cancelledDate: result.cancelledDate,
    );
  }
}
