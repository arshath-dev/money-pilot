import 'package:drift/drift.dart';
import '../../features/notes/models/note_model.dart';
import '../local/app_database.dart';

class DriftNotesRepository {
  final AppDatabase _db;

  DriftNotesRepository(this._db);

  Future<List<NoteModel>> getAllNotes() async {
    final result = await (_db.select(_db.notes)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc)]))
        .get();
    return result.map((data) => NoteModel.fromData(data)).toList();
  }

  Future<NoteModel?> getNoteById(String id) async {
    final result = await (_db.select(_db.notes)
          ..where((t) => t.id.equals(id))
          ..where((t) => t.deletedAt.isNull()))
        .getSingleOrNull();
    
    if (result == null) return null;
    return NoteModel.fromData(result);
  }

  Future<void> insertNote(NoteModel note) async {
    await _db.into(_db.notes).insert(
          note.toCompanion(),
          mode: InsertMode.replace,
        );
  }

  Future<void> updateNote(NoteModel note) async {
    final companion = note.toCompanion().copyWith(
          updatedAt: Value(DateTime.now()),
        );
    
    await (_db.update(_db.notes)..where((t) => t.id.equals(note.id))).write(companion);
  }

  Future<void> softDeleteNote(String id) async {
    await (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
      NotesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
