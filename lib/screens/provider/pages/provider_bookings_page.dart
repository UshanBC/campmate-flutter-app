import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';

class ProviderBookingsPage extends StatelessWidget {
  const ProviderBookingsPage({super.key});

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
                Tab(text: 'Pending'),
                Tab(text: 'Confirmed'),
                Tab(text: 'Completed'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ProviderBookingEmptyState(
                  icon: Icons.pending_actions_outlined,
                  title: 'No pending requests',
                  message:
                      'New renter booking requests will appear here.',
                ),
                _ProviderBookingEmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No confirmed bookings',
                  message:
                      'Accepted booking requests will appear here.',
                ),
                _ProviderBookingEmptyState(
                  icon: Icons.check_circle_outline,
                  title: 'No completed rentals',
                  message:
                      'Completed rental records will appear here.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProviderBookingEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _ProviderBookingEmptyState({
    required this.icon,
    required this.title,
    required this.message,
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
              message,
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
