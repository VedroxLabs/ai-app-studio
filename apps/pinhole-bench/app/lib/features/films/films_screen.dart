import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../storage/models.dart';
import 'film_editor_screen.dart';

/// The user's films. Empty on first run: no film or reciprocity data is
/// bundled [B4]. Banner at the end of the list (after the first session).
class FilmsScreen extends StatelessWidget {
  const FilmsScreen({super.key, required this.scope});

  final AppScope scope;

  Future<void> _edit(BuildContext context, [Film? film]) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FilmEditorScreen(scope: scope, film: film),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final services = scope.services;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.filmsTitle)),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final films = scope.store.films;
          return ListView(
            key: const Key('films-list'),
            padding: const EdgeInsets.only(top: 8),
            children: [
              if (films.isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Text(
                    Strings.emptyFilms,
                    key: Key('films-empty'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final f in films)
                Card(
                  key: ValueKey(f.id),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    key: Key('film-${f.id}'),
                    title: Text(f.name),
                    subtitle: Text(Strings.filmLine(f.iso, f.reciprocity)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _edit(context, f),
                  ),
                ),
              ContentBanner(
                ads: services.ads,
                session: services.session,
                hideInFirstSession: true,
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final full = scope.store.films.length >= maxFilms;
          return PinnedBar(
            message: full ? Strings.filmsFull : null,
            child: FilledButton.icon(
              key: const Key('add-film'),
              onPressed: full ? null : () => _edit(context),
              icon: const Icon(Icons.add),
              label: const Text(Strings.addFilm),
            ),
          );
        },
      ),
    );
  }
}
