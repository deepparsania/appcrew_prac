import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/note_model.dart';
import '../data/notes_repository.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository(Supabase.instance.client);
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final notesListProvider = FutureProvider.autoDispose<List<Note>>((ref) async {
  final repo = ref.watch(notesRepositoryProvider);
  return await repo.getNotes();
});

final filteredNotesProvider =
    Provider.autoDispose<AsyncValue<List<Note>>>((ref) {
  final notesAsync = ref.watch(notesListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();

  return notesAsync.whenData((notes) {
    if (query.isEmpty) return notes;
    return notes.where((note) {
      return note.title.toLowerCase().contains(query);
    }).toList();
  });
});

// Controller for CRUD actions
class NotesController extends StateNotifier<AsyncValue<void>> {
  final NotesRepository _repository;
  final Ref _ref;

  NotesController(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> createNote(String title, String content) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.createNote(title, content);
      _ref.refresh(notesListProvider); // Refresh list
    });
  }

  Future<void> updateNote(String id, String title, String content) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.updateNote(id, title, content);
      _ref.refresh(notesListProvider);
    });
  }

  Future<void> deleteNote(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _repository.deleteNote(id);
      _ref.refresh(notesListProvider);
    });
  }
}

final notesControllerProvider =
    StateNotifierProvider<NotesController, AsyncValue<void>>((ref) {
  return NotesController(ref.watch(notesRepositoryProvider), ref);
});
