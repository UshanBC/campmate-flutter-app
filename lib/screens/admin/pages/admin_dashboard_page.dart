import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, int>>(
      stream: AdminService().dashboardCounts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final c = snapshot.data!;
        final cards = <(IconData, String, int)>[
          (Icons.people_outline, 'Users', c['users'] ?? 0),
          (Icons.hiking_outlined, 'Renters', c['renters'] ?? 0),
          (Icons.storefront_outlined, 'Providers', c['providers'] ?? 0),
          (Icons.inventory_2_outlined, 'Gear', c['gear'] ?? 0),
          (Icons.calendar_month_outlined, 'Bookings', c['bookings'] ?? 0),
          (Icons.landscape_outlined, 'Camping Spots', c['campingSpots'] ?? 0),
        ];
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.campGreen,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'CampMate Administration',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, i) {
                final card = cards[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(card.$1, color: AppColors.campGreen, size: 32),
                      const SizedBox(height: 8),
                      Text('${card.$3}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      Text(card.$2, style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
