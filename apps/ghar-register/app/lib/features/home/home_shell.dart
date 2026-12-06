import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../aaj/aaj_screen.dart';
import '../hisaab/hisaab_list_screen.dart';
import '../settings/settings_screen.dart';
import '../vendors/vendors_screen.dart';

/// Bottom navigation. Aaj is the home tab (uniqueness U1). Only the visible
/// tab is built, so a banner exists only while Aaj or Vendors is on screen.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _names = ['aaj', 'vendors', 'hisaab', 'settings'];

  @override
  void initState() {
    super.initState();
    _log();
  }

  void _log() =>
      AppScope.read(context).services.analytics.logScreen(_names[_tab]);

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      body: switch (_tab) {
        0 => const AajScreen(),
        1 => const VendorsScreen(),
        2 => const HisaabListScreen(),
        _ => const SettingsScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          _log();
        },
        destinations: [
          NavigationDestination(
            key: const Key('tab-aaj'),
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: s.tabAaj,
          ),
          NavigationDestination(
            key: const Key('tab-vendors'),
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: s.tabVendors,
          ),
          NavigationDestination(
            key: const Key('tab-hisaab'),
            icon: const Icon(Icons.fact_check_outlined),
            selectedIcon: const Icon(Icons.fact_check),
            label: s.tabHisaab,
          ),
          NavigationDestination(
            key: const Key('tab-settings'),
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: s.tabSettings,
          ),
        ],
      ),
    );
  }
}
