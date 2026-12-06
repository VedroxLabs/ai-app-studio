import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../core/app_scope.dart';
import '../questions/question.dart';

/// One large checkbox per question deck.
class DeckChoices extends StatelessWidget {
  const DeckChoices({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    return Column(
      children: [
        for (final d in kDecks)
          CheckboxListTile(
            key: ValueKey('deck-$d'),
            contentPadding: EdgeInsets.zero,
            value: ctrl.decks.contains(d),
            title: Text(s.deckName(d)),
            onChanged: (v) => ctrl.setDeck(d, v ?? false),
          ),
      ],
    );
  }
}
