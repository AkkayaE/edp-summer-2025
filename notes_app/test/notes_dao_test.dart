import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('insert, read, update and delete a note', () async {
    final dao = db.notesDao;

    final id = await dao.insertNote(
      NotesCompanion.insert(title: 'First note', content: 'Hello Drift'),
    );

    var note = await dao.getNoteById(id);
    expect(note, isNotNull);
    expect(note!.title, 'First note');

    await dao.updateNote(note.copyWith(title: 'Renamed'));
    note = await dao.getNoteById(id);
    expect(note!.title, 'Renamed');

    await dao.deleteNote(id);
    expect(await dao.getNoteById(id), isNull);
  });

  test('watchNotes filters by search query', () async {
    final dao = db.notesDao;
    await dao.insertNote(
      NotesCompanion.insert(title: 'Groceries', content: 'Milk and eggs'),
    );
    await dao.insertNote(
      NotesCompanion.insert(title: 'Workout', content: 'Leg day'),
    );

    final filtered = await dao.watchNotes(query: 'milk').first;
    expect(filtered, hasLength(1));
    expect(filtered.single.title, 'Groceries');
  });
}
