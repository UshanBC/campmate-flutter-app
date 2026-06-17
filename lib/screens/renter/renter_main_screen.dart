import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import 'pages/explore_page.dart';
import 'pages/gear_marketplace_page.dart';
import 'pages/my_bookings_page.dart';
import 'pages/renter_profile_page.dart';

class RenterMainScreen extends StatefulWidget {
  const RenterMainScreen({super.key});

  @override
  State<RenterMainScreen> createState() => _RenterMainScreenState();
}

class _RenterMainScreenState extends State<RenterMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    ExplorePage(),
    GearMarketplacePage(),
    MyBookingsPage(),
    RenterProfilePage(),
  ];

  final List<String> _titles = const [
    'Explore',
    'Gear Marketplace',
    'My Bookings',
    'Profile',
  ];

  void _changePage(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_titles[_selectedIndex]),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifications will be added later.'),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_outlined),
            ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _changePage,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEFE2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(
              Icons.explore,
              color: AppColors.campGreen,
            ),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.backpack_outlined),
            selectedIcon: Icon(
              Icons.backpack,
              color: AppColors.campGreen,
            ),
            label: 'Gear',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(
              Icons.calendar_month,
              color: AppColors.campGreen,
            ),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(
              Icons.person,
              color: AppColors.campGreen,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
