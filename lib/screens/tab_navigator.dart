import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'home_screen.dart';
import 'alerts_screen.dart';
import 'news_screen.dart';
import 'profile_screen.dart';
import 'settings/settings_screen.dart';

class TabNavigator extends StatefulWidget {
  const TabNavigator({Key? key}) : super(key: key);

  @override
  State<TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<TabNavigator> {
  int _currentIndex = 0;
  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _initScreens();
  }

  void _initScreens() {
    _screens.addAll([
      const HomeScreen(),
      _buildLazyScreen(1),
      _buildLazyScreen(2),
      _buildLazyScreen(3),
    ]);
  }

  // Construye un widget placeholder que cargará la pestaña real solo cuando se necesite
  Widget _buildLazyScreen(int index) {
    return Builder(
      builder: (context) {
        return FutureBuilder(
          future: Future.delayed(Duration.zero),
          builder: (context, snapshot) {
            switch (index) {
              case 1:
                return const NewsScreen();
              case 2:
                return const AlertsScreen();
              case 3:
                return const SettingsScreen();
              default:
                return const HomeScreen();
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: localizations.homeTabTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.article),
            label: localizations.newsTabTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.notifications),
            label: localizations.alertsTabTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: localizations.settingsTabTitle,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
        },
        child: const Icon(Icons.person),
        tooltip: 'Profil',
      ),
    );
  }
}
