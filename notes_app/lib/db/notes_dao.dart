import 'package:drift/drift.dart';

import 'app_database.dart';

part 'notes_dao.g.dart';

/// Data access object exposing all CRUD operations for the [Notes] table.
@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  /// Watches every note, pinned notes first, most recently updated on top.
  ///
  /// When [query] is non-empty, only notes whose title or content contains
  /// the query (case-insensitive) are emitted.
  Stream<List<Note>> watchNotes({String query = ''}) {
    final statement = select(notes);
    if (query.trim().isNotEmpty) {
      final pattern = '%${query.trim().toLowerCase()}%';
      statement.where(
        (n) => n.title.lower().like(pattern) | n.content.lower().like(pattern),
      );
    }
    statement.orderBy([
      (n) => OrderingTerm.desc(n.isPinned),
      (n) => OrderingTerm.desc(n.updatedAt),
    ]);
    return statement.watch();
  }

  /// Watches a single note so the details screen reacts to edits.
  Stream<Note?> watchNoteById(int id) =>
      (select(notes)..where((n) => n.id.equals(id))).watchSingleOrNull();

  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((n) => n.id.equals(id))).getSingleOrNull();

  Future<int> insertNote(NotesCompanion entry) => into(notes).insert(entry);

  Future<bool> updateNote(Note note) => update(notes).replace(note);

  Future<int> deleteNote(int id) =>
      (delete(notes)..where((n) => n.id.equals(id))).go();
}
