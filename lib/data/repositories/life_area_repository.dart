import '../models/life_area_model.dart';

abstract class LifeAreaRepository {
  Future<List<LifeAreaModel>> getAllLifeAreas({bool includeDeleted = false});
  Future<LifeAreaModel?> getLifeAreaById(String id);
  Future<void> insertLifeArea(LifeAreaModel lifeArea);
  Future<void> updateLifeArea(LifeAreaModel lifeArea);
  Future<void> deleteLifeArea(String id); // soft delete
  Future<void> seedDefaultLifeAreas();
}
