import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/note_model.dart';
import 'notes_controller.dart';

class AddEditNoteScreen extends ConsumerStatefulWidget {
  final String? noteId;

  const AddEditNoteScreen({super.key, this.noteId});

  @override
  ConsumerState<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends ConsumerState<AddEditNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.noteId != null) {
      _isEditing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final notes = ref.read(notesListProvider).value;
        if (notes != null) {
          final note = notes.firstWhere((n) => n.id == widget.noteId,
              orElse: () => Note(
                  id: '',
                  title: '',
                  content: '',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  userId: ''));
          if (note.id.isNotEmpty) {
            _titleController.text = note.title;
            _contentController.text = note.content;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_formKey.currentState!.validate()) {
      if (_isEditing) {
        await ref.read(notesControllerProvider.notifier).updateNote(
              widget.noteId!,
              _titleController.text.trim(),
              _contentController.text.trim(),
            );
      } else {
        await ref.read(notesControllerProvider.notifier).createNote(
              _titleController.text.trim(),
              _contentController.text.trim(),
            );
      }
      if (mounted) context.pop();
    }
  }

  Future<void> _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref
          .read(notesControllerProvider.notifier)
          .deleteNote(widget.noteId!);
      if (mounted) context.go('/'); // Go back to list
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(notesControllerProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Note' : 'Add Note'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: isLoading ? null : _deleteNote,
            ),
          IconButton(
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check),
            onPressed: isLoading ? null : _saveNote,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Title',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  fillColor: Colors.transparent, // Override theme
                ),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold, color: Colors.black87),
                textInputAction: TextInputAction.next,
                validator: (val) =>
                    val == null || val.isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    hintText: 'Start typing...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    fillColor: Colors.transparent,
                  ),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(height: 1.5),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Content is required' : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
