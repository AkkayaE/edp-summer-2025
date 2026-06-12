import 'package:get_it/get_it.dart';

import '../db/app_database.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../repositories/notes_repository.dart';
import '../services/api_service.dart';

final getIt = GetIt.instance;

/// Registers the database, services, repositories and providers in get_it.
///
/// Called once from `main()` before `runApp`; the providers registered here
/// are then handed to the widget tree through `MultiProvider`.
void setupLocator() {
  getIt.registerLazySingleton<AppDatabase>(AppDatabase.new);

  getIt.registerLazySingleton<ApiService>(ApiService.new);

  getIt.registerLazySingleton<NotesRepository>(
    () => NotesRepository(
      dao: getIt<AppDatabase>().notesDao,
      apiService: getIt<ApiService>(),
    ),
  );

  getIt.registerLazySingleton<NotesProvider>(
    () => NotesProvider(repository: getIt<NotesRepository>()),
  );

  getIt.registerLazySingleton<ThemeProvider>(ThemeProvider.new);
}
