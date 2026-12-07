import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/drift_notes_repository.dart';
import '../models/note_model.dart';
import 'package:uuid/uuid.dart';
import '../../../data/repositories/providers.dart';

final notesRepositoryProvider = Provider<DriftNotesRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return DriftNotesRepository(db);
});

final notesProvider = StateNotifierProvider<NotesNotifier, AsyncValue<List<NoteModel>>>((ref) {
  final repository = ref.watch(notesRepositoryProvider);
  final notifier = NotesNotifier(repository);
  // Notes show linked clients, projects and transactions: reload after saves.
  ref.listen(dbRevisionProvider, (_, __) => notifier.loadNotes());
  return notifier;
});

class NotesNotifier extends StateNotifier<AsyncValue<List<NoteModel>>> {
  final DriftNotesRepository _repository;

  NotesNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    // Keep showing the current notes while reloading; only the first load
    // shows a spinner (a note page would otherwise flash "not found").
    if (!state.hasValue) state = const AsyncValue.loading();
    try {
      final notes = await _repository.getAllNotes();
      state = AsyncValue.data(notes);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addNote({
    required String title,
    required String content,
    required String type,
    String? category,
    String priority = 'medium',
    DateTime? reminderAt,
    bool pinned = false,
    bool favorite = false,
    String? linkedClientId,
    String? linkedProjectId,
    String? linkedTransactionId,
    String? linkedPendingPaymentId,
    String? linkedSubscriptionId,
    String? linkedWishlistId,
    String? linkedTravelId,
    String? linkedAccountId,
    String? linkedPersonName,
    List<String> tags = const [],
  }) async {
    try {
      final now = DateTime.now();
      final newNote = NoteModel(
        id: const Uuid().v4(),
        title: title,
        content: content,
        type: type,
        category: category,
        priority: priority,
        status: 'open',
        pinned: pinned,
        favorite: favorite,
        reminderAt: reminderAt,
        linkedClientId: linkedClientId,
        linkedProjectId: linkedProjectId,
        linkedTransactionId: linkedTransactionId,
        linkedPendingPaymentId: linkedPendingPaymentId,
        linkedSubscriptionId: linkedSubscriptionId,
        linkedWishlistId: linkedWishlistId,
        linkedTravelId: linkedTravelId,
        linkedAccountId: linkedAccountId,
        linkedPersonName: linkedPersonName,
        tags: tags,
        createdAt: now,
        updatedAt: now,
      );
      
      await _repository.insertNote(newNote);
      await loadNotes();
    } catch (e) {
      // Ignore or handle
      rethrow;
    }
  }

  Future<void> updateNote(NoteModel note) async {
    try {
      await _repository.updateNote(note);
      await loadNotes();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _repository.softDeleteNote(id);
      await loadNotes();
    } catch (e) {
      rethrow;
    }
  }
}

final noteByIdProvider = Provider.family<NoteModel?, String>((ref, id) {
  final notesState = ref.watch(notesProvider);
  return notesState.maybeWhen(
    skipLoadingOnReload: true,
    data: (notes) => notes.cast<NoteModel?>().firstWhere((n) => n?.id == id, orElse: () => null),
    orElse: () => null,
  );
});
