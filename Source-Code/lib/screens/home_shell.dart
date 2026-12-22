import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import 'dashboard_screen.dart';
import 'explore_screen.dart';
import 'negotiate_screen.dart';
import 'settings_screen.dart';
import 'share_screen.dart';
import 'trends_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const List<NavigationDestination> _destinations = <NavigationDestination>[
    NavigationDestination(icon: Icon(Icons.analytics_outlined), selectedIcon: Icon(Icons.analytics), label: 'Benchmark'),
    NavigationDestination(icon: Icon(Icons.travel_explore_outlined), selectedIcon: Icon(Icons.travel_explore), label: 'Explore'),
    NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'Share'),
    NavigationDestination(icon: Icon(Icons.trending_up_outlined), selectedIcon: Icon(Icons.trending_up), label: 'Trends'),
    NavigationDestination(icon: Icon(Icons.handshake_outlined), selectedIcon: Icon(Icons.handshake), label: 'Negotiate'),
  ];

  static const List<String> _titles = <String>[
    'Your Benchmark',
    'Explore Market Data',
    'Share Anonymously',
    'Market Trends',
    'Negotiation Guide',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final index = controller.selectedTab.clamp(0, _destinations.length - 1).toInt();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.workspace_premium_outlined,
                  size: 19, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_titles[index]),
                Text(
                  'Career Specific Applications',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Settings & privacy',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: index,
          children: const <Widget>[
            DashboardScreen(),
            ExploreScreen(),
            ShareScreen(),
            TrendsScreen(),
            NegotiateScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: controller.setTab,
        destinations: _destinations,
      ),
    );
  }
}
