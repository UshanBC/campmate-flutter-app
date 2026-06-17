import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import 'pages/provider_bookings_page.dart';
import 'pages/provider_dashboard_page.dart';
import 'pages/provider_listings_page.dart';
import 'pages/provider_profile_page.dart';

class ProviderMainScreen extends StatefulWidget {
  const ProviderMainScreen({super.key});

  @override
  State<ProviderMainScreen> createState() => _ProviderMainScreenState();
}

class _ProviderMainScreenState extends State<ProviderMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    ProviderDashboardPage(),
    ProviderListingsPage(),
    ProviderBookingsPage(),
    ProviderProfilePage(),
  ];

  final List<String> _titles = const [
    'Provider Dashboard',
    'My Gear Listings',
    'Booking Requests',
    'Provider Profile',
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home,
              color: AppColors.campGreen,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(
              Icons.inventory_2,
              color: AppColors.campGreen,
            ),
            label: 'Listings',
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
