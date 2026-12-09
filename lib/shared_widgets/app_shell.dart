import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Clean mobile-first bottom navigation shell with SafeArea protection for system nav bar.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final navBg =
        Theme.of(context).navigationBarTheme.backgroundColor ?? Colors.white;
    return Scaffold(
      body: SafeArea(
        top: false,
        bottom: false,
        child: navigationShell,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(
            top: BorderSide(
              color:
                  Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
              width: 0.8,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              );
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.north_east_rounded),
                selectedIcon: Icon(Icons.north_east_rounded),
                label: 'Lending',
              ),
              NavigationDestination(
                icon: Icon(Icons.south_west_rounded),
                selectedIcon: Icon(Icons.south_west_rounded),
                label: 'Borrowing',
              ),
              NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group_rounded),
                label: 'Shared',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_rounded),
                selectedIcon: Icon(Icons.menu_rounded),
                label: 'Menu',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
