import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';

class ProviderListingsPage extends StatelessWidget {
  const ProviderListingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 90,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 18),
            const Text(
              'No Gear Listings',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your camping equipment listings will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Add Gear will be implemented in Step 3.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add New Gear'),
            ),
          ],
        ),
      ),
    );
  }
}
