import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../providers/notes_provider.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';

/// Details screen for a single note; receives the note id as a route
/// parameter and stays reactive through a Drift stream.
class NoteDetailsView extends StatelessWidget {
  const NoteDetailsView({super.key, required this.noteId});

  final int noteId;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<NotesProvider>();

    return StreamBuilder<Note?>(
      stream: provider.watchNote(noteId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final note = snapshot.data;
        if (note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Note not found')),
            body: const Center(
              child: Text('This note does not exist (it may have been deleted).'),
            ),
          );
        }

        final accent = NoteColors.of(note.colorIndex);
        final created = DateFormat.yMMMMd().add_Hm().format(note.createdAt);
        final updated = DateFormat.yMMMMd().add_Hm().format(note.updatedAt);

        return Scaffold(
          appBar: AppBar(
            title: Text(note.title, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: note.isPinned ? 'Unpin' : 'Pin',
                icon: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                ),
                onPressed: () => provider.togglePin(note),
              ),
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.goNamed(
                  AppRoutes.noteEdit,
                  pathParameters: {'id': '$noteId'},
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Created $created  ·  Updated $updated',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    note.content,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(height: 1.6),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
