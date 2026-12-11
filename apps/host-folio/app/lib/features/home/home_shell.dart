import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../dinners/dinner_screen.dart';
import '../dinners/dinners_screen.dart';
import '../dishbook/dish_book_screen.dart';
import '../guests/guests_screen.dart';
import '../monogram/monogram_screen.dart';
import '../settings/settings_screen.dart';

/// Dinners (home), Guests and Dish book, with Monogram & edition and
/// Settings in the app bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services});

  final StudioBaseServices services;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _titles = [
    Strings.appName,
    Strings.guestsTitle,
    Strings.dishBookTitle,
  ];

  Future<void> _newDinner() async {
    final controller = FolioScope.read(context);
    final dinner = await controller.newDinner();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DinnerScreen(dinnerId: dinner.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            tooltip: Strings.monogramTitle,
            icon: const Glyph('crest'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MonogramScreen()),
            ),
          ),
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(services: widget.services),
              ),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: switch (_tab) {
          0 => const DinnersScreen(key: ValueKey('dinners')),
          1 => const GuestsScreen(key: ValueKey('guests')),
          _ => const DishBookScreen(key: ValueKey('dishes')),
        },
      ),
      floatingActionButton: switch (_tab) {
        0 => FloatingActionButton.extended(
          onPressed: _newDinner,
          icon: const Icon(Icons.add),
          label: const Text(Strings.newDinner),
        ),
        1 => FloatingActionButton.extended(
          onPressed: () => addGuestFlow(context),
          icon: const Icon(Icons.person_add_alt),
          label: const Text(Strings.addGuest),
        ),
        _ => null,
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Glyph('dinner'),
            label: Strings.navDinners,
          ),
          NavigationDestination(
            icon: Glyph('guests'),
            label: Strings.navGuests,
          ),
          NavigationDestination(
            icon: Glyph('note'),
            label: Strings.navDishBook,
          ),
        ],
      ),
    );
  }
}
