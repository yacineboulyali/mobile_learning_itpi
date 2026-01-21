import 'package:flutter/material.dart';

import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/search_tab.dart';
import 'new_question_screen.dart';
import '../l10n/app_localizations.dart';
import '../widgets/offline_banner.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  Key _homeTabKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final List<Widget> pages = [
      HomeTab(key: _homeTabKey),
      const SearchTab(),
      const ProfileTab(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          // Tablet / Desktop Layout
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: IconThemeData(
                    color: Theme.of(context).primaryColor,
                  ),
                  unselectedIconTheme: IconThemeData(
                    color: Theme.of(context).disabledColor,
                  ),
                  selectedLabelTextStyle: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedLabelTextStyle: TextStyle(
                    color: Theme.of(context).disabledColor,
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_filled),
                      label: Text(l10n.home),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.search),
                      label: Text(l10n.search),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text(l10n.profile),
                    ),
                  ],
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: FloatingActionButton(
                      elevation: 0,
                      mini: true,
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NewQuestionScreen(),
                          ),
                        );
                        // Refresh Home Tab
                        setState(() {
                          _homeTabKey = UniqueKey();
                          _selectedIndex = 0; // Go to home
                        });
                      },
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: OfflineWrapper(
                    child: IndexedStack(index: _selectedIndex, children: pages),
                  ),
                ),
              ],
            ),
          );
        } else {
          // Mobile Layout
          return Scaffold(
            body: OfflineWrapper(
              child: IndexedStack(index: _selectedIndex, children: pages),
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NewQuestionScreen(),
                  ),
                );
                // Refresh Home Tab
                setState(() {
                  _homeTabKey = UniqueKey();
                  _selectedIndex = 0; // Go to home
                });
              },
              backgroundColor: Theme.of(context).primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() => _selectedIndex = index);
              },
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor: Theme.of(context).disabledColor,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              type: BottomNavigationBarType.fixed,
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_filled),
                  label: l10n.home,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: l10n.search,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  label: l10n.profile,
                ),
              ],
            ),
          );
        }
      },
    );
  }
}
