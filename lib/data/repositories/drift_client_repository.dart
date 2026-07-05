import 'package:drift/drift.dart';
import '../local/app_database.dart';
import '../models/client_model.dart';
import 'client_repository.dart';

class DriftClientRepository implements ClientRepository {
  final AppDatabase _db;

  DriftClientRepository(this._db);

  @override
  Future<List<ClientModel>> getClients() async {
    final query = _db.select(_db.clients)..where((c) => c.deletedAt.isNull());
    query.orderBy([(c) => OrderingTerm(expression: c.name, mode: OrderingMode.asc)]);
    final rows = await query.get();
    return rows.map(_mapToModel).toList();
  }

  @override
  Future<ClientModel?> getClientById(String id) async {
    final query = _db.select(_db.clients)..where((c) => c.id.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapToModel(row);
  }

  @override
  Future<void> addClient(ClientModel client) async {
    await _db.into(_db.clients).insert(_mapToCompanion(client));
  }

  @override
  Future<void> updateClient(ClientModel client) async {
    await _db.update(_db.clients).replace(_mapToCompanion(client));
  }

  @override
  Future<void> deleteClient(String id) async {
    await (_db.update(_db.clients)..where((c) => c.id.equals(id)))
        .write(ClientsCompanion(deletedAt: Value(DateTime.now())));
  }

  ClientModel _mapToModel(Client row) {
    return ClientModel(
      id: row.id,
      name: row.name,
      phone: row.phone,
      email: row.email,
      companyName: row.companyName,
      status: row.status,
      note: row.note,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  ClientsCompanion _mapToCompanion(ClientModel model) {
    return ClientsCompanion(
      id: Value(model.id),
      name: Value(model.name),
      phone: Value(model.phone),
      email: Value(model.email),
      companyName: Value(model.companyName),
      status: Value(model.status),
      note: Value(model.note),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      deletedAt: Value(model.deletedAt),
    );
  }
}
