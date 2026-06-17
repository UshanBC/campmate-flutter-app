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
  int _selectedIndex = 0;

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

  void _selectPage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openCampingSpots() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ManageCampingSpotsPage(),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await AuthService().logout();

      if (!mounted) {
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to sign out: $error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,

      appBar: AppBar(
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Manage Camping Spots',
            onPressed: _openCampingSpots,
            icon: const Icon(
              Icons.landscape_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Sign Out',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),

      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),

      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(
          backgroundColor: Colors.white,

          // Light green selected-tab background
          indicatorColor: Color(0xFFDCEFE2),

          elevation: 4,

          surfaceTintColor: Colors.white,

          labelTextStyle:
              MaterialStatePropertyAll<TextStyle>(
            TextStyle(
              fontSize: 11,
              color: Colors.black87,
            ),
          ),
        ),
        child: NavigationBar(
          height: 72,
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectPage,
          animationDuration:
              const Duration(milliseconds: 250),
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.dashboard_outlined,
                color: Colors.black54,
              ),
              selectedIcon: Icon(
                Icons.dashboard,
                color: AppColors.campGreen,
              ),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.people_outline,
                color: Colors.black54,
              ),
              selectedIcon: Icon(
                Icons.people,
                color: AppColors.campGreen,
              ),
              label: 'Users',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.inventory_2_outlined,
                color: Colors.black54,
              ),
              selectedIcon: Icon(
                Icons.inventory_2,
                color: AppColors.campGreen,
              ),
              label: 'Gear',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.calendar_month_outlined,
                color: Colors.black54,
              ),
              selectedIcon: Icon(
                Icons.calendar_month,
                color: AppColors.campGreen,
              ),
              label: 'Bookings',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.reviews_outlined,
                color: Colors.black54,
              ),
              selectedIcon: Icon(
                Icons.reviews,
                color: AppColors.campGreen,
              ),
              label: 'Reviews',
            ),
          ],
        ),
      ),
    );
  }
}