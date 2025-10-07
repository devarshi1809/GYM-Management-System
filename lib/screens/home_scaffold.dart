import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'members_screen.dart';
import 'fees_screen.dart';
import 'attendance_screen.dart';
import 'profile_screen.dart';
import 'package:provider/provider.dart';
import '../providers/tab_provider.dart';

class HomeScaffold extends StatefulWidget {
  const HomeScaffold({super.key});

  @override
  State<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends State<HomeScaffold> {
  final pages = const [DashboardScreen(), MembersScreen(), FeesScreen(), AttendanceScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final tabProv = Provider.of<TabProvider>(context);
    final idx = tabProv.index;
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: idx, children: pages),
      bottomNavigationBar: SafeArea(
        child: NavigationBar(
          selectedIndex: idx,
          onDestinationSelected: (i) => tabProv.setIndex(i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.people_outline), label: 'Members'),
            NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Fees'),
            NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Attendance'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
