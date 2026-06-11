import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../providers/notes_provider.dart';
import '../router/app_router.dart';
import '../widgets/color_picker_row.dart';

/// Create / edit screen with a validated [Form].
///
/// When [noteId] is null the screen creates a new note, otherwise it loads
/// and edits the existing one.
class NoteEditView extends StatefulWidget {
  const NoteEditView({super.key, this.noteId});

  final int? noteId;

  bool get isEditing => noteId != null;

  @override
  State<NoteEditView> createState() => _NoteEditViewState();
}

class _NoteEditViewState extends State<NoteEditView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  int _colorIndex = 0;
  Note? _existingNote;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadNote();
    }
  }

  Future<void> _loadNote() async {
    setState(() => _loading = true);
    final notes = await context
        .read<NotesProvider>()
        .watchNote(widget.noteId!)
        .first;
    if (!mounted) return;
    setState(() {
      _existingNote = notes;
      if (notes != null) {
        _titleController.text = notes.title;
        _contentController.text = notes.content;
        _colorIndex = notes.colorIndex;
      }
      _loading = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final provider = context.read<NotesProvider>();
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (_existingNote != null) {
      await provider.updateNote(
        _existingNote!,
        title: title,
        content: content,
        colorIndex: _colorIndex,
      );
      if (mounted) {
        context.goNamed(
          AppRoutes.noteDetails,
          pathParameters: {'id': '${widget.noteId}'},
        );
      }
    } else {
      final id = await provider.createNote(
        title: title,
        content: content,
        colorIndex: _colorIndex,
      );
      if (mounted) {
        context.goNamed(
          AppRoutes.noteDetails,
          pathParameters: {'id': '$id'},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit note' : 'New note'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      TextFormField(
                        controller: _titleController,
                        autofocus: !widget.isEditing,
                        maxLength: 120,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          hintText: 'e.g. Shopping list',
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty) {
                            return 'Title is required.';
                          }
                          if (v.length < 3) {
                            return 'Title must be at least 3 characters long.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contentController,
                        minLines: 8,
                        maxLines: 20,
                        decoration: const InputDecoration(
                          labelText: 'Content',
                          hintText: 'Write your note here…',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if ((value?.trim() ?? '').isEmpty) {
                            return 'Content cannot be empty.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Color label',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      ColorPickerRow(
                        selectedIndex: _colorIndex,
                        onSelected: (index) =>
                            setState(() => _colorIndex = index),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed:
                                _saving ? null : () => context.pop(),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            onPressed: _saving ? null : _save,
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.save_outlined),
                            label: Text(
                              widget.isEditing ? 'Save changes' : 'Create note',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
