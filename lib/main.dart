import 'package:flutter/material.dart';

import 'data.dart';
import 'screens/calendar_screen.dart';
import 'screens/feasts_screen.dart';
import 'screens/more_screen.dart';
import 'screens/playlists_screen.dart';
import 'screens/today_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SyriacCalendarApp());
}

class SyriacCalendarApp extends StatelessWidget {
  const SyriacCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Syriac Orthodox Calendar',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: FutureBuilder<CalendarData>(
        future: CalendarData.load(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Scaffold(
                body: Center(child: Text('Could not load calendar: ${snap.error}')));
          }
          if (!snap.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return HomeShell(data: snap.data!);
        },
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final CalendarData data;
  const HomeShell({super.key, required this.data});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TodayScreen(data: widget.data),
      CalendarScreen(data: widget.data),
      FeastsScreen(data: widget.data),
      PlaylistsScreen(data: widget.data),
      MoreScreen(data: widget.data),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.church_outlined), selectedIcon: Icon(Icons.church), label: 'Feasts'),
          NavigationDestination(icon: Icon(Icons.smart_display_outlined), selectedIcon: Icon(Icons.smart_display), label: 'Playlists'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}
