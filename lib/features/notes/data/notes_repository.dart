import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/note_model.dart';

class NotesRepository {
  final SupabaseClient _supabase;

  NotesRepository(this._supabase);

  Future<List<Note>> getNotes() async {
    final response = await _supabase
        .from('notes')
        .select()
        .order('updated_at', ascending: false);
    return (response as List).map((e) => Note.fromMap(e)).toList();
  }

  Future<Note> createNote(String title, String content) async {
    final userId = _supabase.auth.currentUser!.id;

    final response = await _supabase
        .from('notes')
        .insert({
          'title': title,
          'content': content,
          'user_id': userId,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        })
        .select()
        .single();

    return Note.fromMap(response);
  }

  Future<Note> updateNote(String id, String title, String content) async {
    final response = await _supabase
        .from('notes')
        .update({
          'title': title,
          'content': content,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .select()
        .single();

    return Note.fromMap(response);
  }

  Future<void> deleteNote(String id) async {
    await _supabase.from('notes').delete().eq('id', id);
  }
}
