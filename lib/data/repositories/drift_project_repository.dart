import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/project_model.dart';
import 'project_repository.dart';

class DriftProjectRepository implements ProjectRepository {
  final AppDatabase _db;

  DriftProjectRepository(this._db);

  @override
  Future<List<ProjectModel>> getProjects() async {
    final query = _db.select(_db.projects)..where((p) => p.deletedAt.isNull());
    query.orderBy([(p) => OrderingTerm(expression: p.createdAt, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<List<ProjectModel>> getProjectsByClientId(String clientId) async {
    final query = _db.select(_db.projects)..where((p) => p.clientId.equals(clientId) & p.deletedAt.isNull());
    query.orderBy([(p) => OrderingTerm(expression: p.createdAt, mode: OrderingMode.desc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<ProjectModel?> getProjectById(String id) async {
    final query = _db.select(_db.projects)..where((p) => p.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> addProject(ProjectModel project) async {
    await _db.into(_db.projects).insert(_mapToCompanion(project));
  }

  @override
  Future<void> updateProject(ProjectModel project) async {
    await _db.update(_db.projects).replace(_mapToCompanion(project));
  }

  @override
  Future<void> deleteProject(String id) async {
    await (_db.update(_db.projects)..where((p) => p.id.equals(id)))
        .write(ProjectsCompanion(deletedAt: Value(DateTime.now())));
  }

  ProjectModel _mapToModel(Project row) {
    return ProjectModel(
      id: row.id,
      clientId: row.clientId,
      title: row.title,
      status: row.status,
      startDate: row.startDate,
      endDate: row.endDate,
      budgetAmount: row.budgetAmount,
      note: row.note,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  ProjectsCompanion _mapToCompanion(ProjectModel model) {
    return ProjectsCompanion(
      id: Value(model.id),
      clientId: Value(model.clientId),
      title: Value(model.title),
      status: Value(model.status),
      startDate: Value(model.startDate),
      endDate: Value(model.endDate),
      budgetAmount: Value(model.budgetAmount),
      note: Value(model.note),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      deletedAt: Value(model.deletedAt),
    );
  }
}
