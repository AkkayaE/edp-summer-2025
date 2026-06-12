import 'package:go_router/go_router.dart';

import '../views/home_view.dart';
import '../views/note_details_view.dart';
import '../views/note_edit_view.dart';

/// Route names used with `context.goNamed` / `context.pushNamed` so views
/// never hardcode path strings.
abstract final class AppRoutes {
  static const home = 'home';
  static const noteCreate = 'note-create';
  static const noteDetails = 'note-details';
  static const noteEdit = 'note-edit';
}

/// GoRouter configuration: 3+ screens with named and parametrized routes.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: AppRoutes.home,
      builder: (context, state) => const HomeView(),
      routes: [
        GoRoute(
          path: 'notes/new',
          name: AppRoutes.noteCreate,
          builder: (context, state) => const NoteEditView(),
        ),
        GoRoute(
          path: 'notes/:id',
          name: AppRoutes.noteDetails,
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return NoteDetailsView(noteId: id);
          },
          routes: [
            GoRoute(
              path: 'edit',
              name: AppRoutes.noteEdit,
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return NoteEditView(noteId: id);
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
