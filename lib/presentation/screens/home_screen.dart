import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'contacts_tab.dart';
import 'favorites_tab.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _currentIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _currentIndex,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(
          index: index,
          children: const [ContactsTab(), FavoritesTab()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          animationDuration: const Duration(milliseconds: 300),
          onDestinationSelected: (i) => _currentIndex.value = i,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Contacts',
            ),
            NavigationDestination(
              icon: Icon(Icons.star_outline_rounded),
              selectedIcon: Icon(Icons.star_rounded),
              label: 'Favorites',
            ),
          ],
        ),
      ),
    );
  }
}
