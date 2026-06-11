import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../db/app_database.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../router/app_router.dart';
import '../widgets/note_card.dart';

/// Home screen: searchable, reactive grid of notes backed by a Drift stream.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    _showMessagesIfAny(context, notesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(
            tooltip: 'Toggle dark / light mode',
            icon: Icon(
              themeProvider.isDark(context)
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => themeProvider.toggle(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: notesProvider.isImporting
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Import sample notes from API',
                    icon: const Icon(Icons.cloud_download_outlined),
                    onPressed: () =>
                        context.read<NotesProvider>().importRemoteNotes(),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goNamed(AppRoutes.noteCreate),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search notes…',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) =>
                  context.read<NotesProvider>().setSearchQuery(value),
            ),
          ),
          Expanded(
            // Requirement 3: the UI reactively updates from the Drift stream.
            child: StreamBuilder<List<Note>>(
              stream: notesProvider.notesStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _CenteredMessage(
                    icon: Icons.error_outline,
                    message: 'Failed to load notes: ${snapshot.error}',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snapshot.data!;
                if (notes.isEmpty) {
                  return _CenteredMessage(
                    icon: Icons.note_alt_outlined,
                    message: notesProvider.searchQuery.isEmpty
                        ? 'No notes yet.\nCreate one or import samples from the API.'
                        : 'No notes match "${notesProvider.searchQuery}".',
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 340,
                    mainAxisExtent: 180,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return NoteCard(
                      note: note,
                      onTap: () => context.goNamed(
                        AppRoutes.noteDetails,
                        pathParameters: {'id': '${note.id}'},
                      ),
                      onTogglePin: () =>
                          context.read<NotesProvider>().togglePin(note),
                      onDelete: () => _confirmDelete(context, note),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note?'),
        content: Text('"${note.title}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<NotesProvider>().deleteNote(note.id);
    }
  }

  /// Shows import success / error feedback as snackbars after the frame.
  void _showMessagesIfAny(BuildContext context, NotesProvider provider) {
    final error = provider.errorMessage;
    final info = provider.infoMessage;
    if (error == null && info == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      if (error != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      } else if (info != null) {
        messenger.showSnackBar(SnackBar(content: Text(info)));
      }
      provider.clearMessages();
    });
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
