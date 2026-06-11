import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../db/notes_dao.dart';
import '../services/api_service.dart';

/// Single source of truth for notes.
///
/// Integrates local data (Drift) and remote data (Dio) — providers only ever
/// talk to this repository, never to the database or the API directly.
class NotesRepository {
  NotesRepository({required NotesDao dao, required ApiService apiService})
      : _dao = dao,
        _apiService = apiService;

  final NotesDao _dao;
  final ApiService _apiService;

  // ---------------------------------------------------------------- local

  Stream<List<Note>> watchNotes({String query = ''}) =>
      _dao.watchNotes(query: query);

  Stream<Note?> watchNote(int id) => _dao.watchNoteById(id);

  Future<Note?> getNote(int id) => _dao.getNoteById(id);

  Future<int> createNote({
    required String title,
    required String content,
    int colorIndex = 0,
  }) {
    return _dao.insertNote(
      NotesCompanion.insert(
        title: title,
        content: content,
        colorIndex: Value(colorIndex),
      ),
    );
  }

  Future<void> updateNote(
    Note note, {
    String? title,
    String? content,
    int? colorIndex,
    bool? isPinned,
  }) {
    return _dao.updateNote(
      note.copyWith(
        title: title ?? note.title,
        content: content ?? note.content,
        colorIndex: colorIndex ?? note.colorIndex,
        isPinned: isPinned ?? note.isPinned,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> togglePin(Note note) =>
      updateNote(note, isPinned: !note.isPinned);

  Future<void> deleteNote(int id) => _dao.deleteNote(id);

  // --------------------------------------------------------------- remote

  /// Downloads sample notes from the REST API and stores them locally.
  ///
  /// Returns the number of imported notes. Network failures surface as
  /// [ApiException] so the provider can expose an error state to the UI.
  Future<int> importRemoteNotes({int limit = 5}) async {
    final remoteNotes = await _apiService.fetchRemoteNotes(limit: limit);
    for (final remote in remoteNotes) {
      await _dao.insertNote(
        NotesCompanion.insert(
          title: remote.title.isEmpty ? 'Imported note' : remote.title,
          content: remote.body,
          colorIndex: Value(remote.id % 5),
        ),
      );
    }
    return remoteNotes.length;
  }
}
