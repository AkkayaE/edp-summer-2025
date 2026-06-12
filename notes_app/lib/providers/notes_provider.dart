import 'package:flutter/foundation.dart';

import '../db/app_database.dart';
import '../repositories/notes_repository.dart';
import '../services/api_service.dart';

/// ChangeNotifier controlling the UI state of the notes screens:
/// search query, import-from-API progress and error messages.
///
/// Note *data* itself stays reactive through Drift streams consumed with
/// [StreamBuilder]; this provider only owns transient UI state and actions.
class NotesProvider extends ChangeNotifier {
  NotesProvider({required NotesRepository repository})
      : _repository = repository;

  final NotesRepository _repository;

  String _searchQuery = '';
  bool _isImporting = false;
  String? _errorMessage;
  String? _infoMessage;

  String get searchQuery => _searchQuery;
  bool get isImporting => _isImporting;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  /// Stream the home screen subscribes to; re-created when the query changes.
  Stream<List<Note>> get notesStream =>
      _repository.watchNotes(query: _searchQuery);

  Stream<Note?> watchNote(int id) => _repository.watchNote(id);

  void setSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<int> createNote({
    required String title,
    required String content,
    required int colorIndex,
  }) {
    return _repository.createNote(
      title: title,
      content: content,
      colorIndex: colorIndex,
    );
  }

  Future<void> updateNote(
    Note note, {
    required String title,
    required String content,
    required int colorIndex,
  }) {
    return _repository.updateNote(
      note,
      title: title,
      content: content,
      colorIndex: colorIndex,
    );
  }

  Future<void> togglePin(Note note) => _repository.togglePin(note);

  Future<void> deleteNote(int id) => _repository.deleteNote(id);

  /// Imports sample notes from the REST API, exposing loading and error
  /// state for the UI.
  Future<void> importRemoteNotes() async {
    _isImporting = true;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();

    try {
      final count = await _repository.importRemoteNotes();
      _infoMessage = 'Imported $count notes from the API.';
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Something went wrong while importing notes.';
    } finally {
      _isImporting = false;
      notifyListeners();
    }
  }

  /// Called by the UI after showing a snackbar/banner for the messages.
  void clearMessages() {
    _errorMessage = null;
    _infoMessage = null;
  }
}
