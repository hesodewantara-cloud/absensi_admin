import 'package:absensi_admin/screens/attendance_management_screen.dart';
import 'package:absensi_admin/screens/dashboard_screen.dart';
import 'package:absensi_admin/screens/login_screen.dart';
import 'package:absensi_admin/screens/rooms_management_screen.dart';
import 'package:absensi_admin/screens/settings_screen.dart';
import 'package:absensi_admin/screens/sick_leaves_management_screen.dart';
import 'package:absensi_admin/screens/users_management_screen.dart';
import 'package:absensi_admin/services/auth_service.dart';
import 'package:absensi_admin/widgets/fade_page_route.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const UsersManagementScreen(),
    const RoomsManagementScreen(),
    const AttendanceManagementScreen(),
    const SickLeavesManagementScreen(),
  ];

  final List<String> _appBarTitles = [
    'Dashboard',
    'Manage Users',
    'Manage Rooms',
    'Attendance Records',
    'Sick Leave Requests',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await AuthService().signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: Text(
            _appBarTitles[_selectedIndex],
            key: ValueKey<String>(_appBarTitles[_selectedIndex]),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                FadePageRoute(child: const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.house),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.users),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.mapPin),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.solidClock),
            label: 'Attendance',
          ),
          BottomNavigationBarItem(
            icon: Icon(FontAwesomeIcons.solidHospital),
            label: 'Sick Leaves',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}