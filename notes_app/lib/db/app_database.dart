import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'notes_dao.dart';

part 'app_database.g.dart';

/// Drift table that stores every note of the application.
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get content => text()();

  /// Index into [NoteColors.palette]; lets the user color-code notes.
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// The single Drift database of the app.
///
/// `drift_flutter` picks the right sqlite3 implementation for the current
/// desktop platform (Windows / macOS / Linux) and stores the file in the
/// application support directory.
@DriftDatabase(tables: [Notes], daos: [NotesDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'notes_app_db'));

  /// In-memory constructor used by widget/unit tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}
