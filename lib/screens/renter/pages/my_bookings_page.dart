import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            color: Colors.white,
            child: TabBar(
              labelColor: AppColors.campGreen,
              unselectedLabelColor: Colors.black54,
              indicatorColor: AppColors.campGreen,
              tabs: [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
                Tab(text: 'Cancelled'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _EmptyBookingView(
                  icon: Icons.calendar_month_outlined,
                  title: 'No upcoming bookings',
                  subtitle:
                      'Your confirmed and pending bookings will appear here.',
                ),
                _EmptyBookingView(
                  icon: Icons.check_circle_outline,
                  title: 'No completed bookings',
                  subtitle:
                      'Your completed camping gear rentals will appear here.',
                ),
                _EmptyBookingView(
                  icon: Icons.cancel_outlined,
                  title: 'No cancelled bookings',
                  subtitle:
                      'Cancelled booking information will appear here.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBookingView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyBookingView({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 90,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
