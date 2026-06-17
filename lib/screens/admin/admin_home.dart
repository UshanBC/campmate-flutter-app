import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/manage_bookings_page.dart';
import 'pages/manage_camping_spots_page.dart';
import 'pages/manage_gear_page.dart';
import 'pages/manage_reviews_page.dart';
import 'pages/manage_users_page.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _index = 0;

  final List<Widget> _pages = const [
    AdminDashboardPage(),
    ManageUsersPage(),
    ManageGearPage(),
    ManageBookingsPage(),
    ManageReviewsPage(),
  ];

  final List<String> _titles = const [
    'Admin Dashboard',
    'Manage Users',
    'Manage Gear',
    'Manage Bookings',
    'Manage Reviews',
  ];

  Future<void> _logout() async {
    await AuthService().logout();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text(_titles[_index]),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Manage Camping Spots',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ManageCampingSpotsPage(),
                ),
              );
            },
            icon: const Icon(Icons.landscape_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Gear',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.reviews_outlined),
            selectedIcon: Icon(Icons.reviews),
            label: 'Reviews',
          ),
        ],
      ),
    );
  }
}
