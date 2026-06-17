import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/gear_item.dart';
import '../../../services/gear_service.dart';
import '../add_edit_gear_screen.dart';

class ProviderDashboardPage extends StatelessWidget {
  const ProviderDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final GearService gearService = GearService();

    return StreamBuilder<List<GearItem>>(
      stream: gearService.getProviderGear(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _DashboardError(
            message: snapshot.error.toString(),
          );
        }

        final List<GearItem> items = snapshot.data ?? [];

        final int availableCount = items
            .where((item) => item.isAvailable)
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProviderWelcomeCard(
                user: user,
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: items.length.toString(),
                      label: 'Listings',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      value: availableCount.toString(),
                      label: 'Available',
                      icon: Icons.check_circle_outline,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: _StatCard(
                      value: '0',
                      label: 'Bookings',
                      icon: Icons.calendar_month_outlined,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Recent Gear Listings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              if (snapshot.connectionState ==
                  ConnectionState.waiting)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (items.isEmpty)
                const _EmptyRecentGear()
              else
                ...items.take(3).map(
                      (item) => _RecentGearCard(
                        item: item,
                      ),
                    ),

              const SizedBox(height: 18),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const AddEditGearScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add New Gear'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(
                    double.infinity,
                    50,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProviderWelcomeCard extends StatelessWidget {
  final User? user;

  const _ProviderWelcomeCard({
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final String displayName =
        user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Camping Gear Provider';

    final String photoUrl = user?.photoURL?.trim() ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.darkGreen,
            AppColors.campGreen,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 68,
              height: 68,
              child: photoUrl.isEmpty
                  ? const ColoredBox(
                      color: Colors.white,
                      child: Center(
                        child: Icon(
                          Icons.storefront_outlined,
                          size: 38,
                          color: AppColors.campGreen,
                        ),
                      ),
                    )
                  : Image.network(
                      photoUrl,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        return const ColoredBox(
                          color: Colors.white,
                          child: Center(
                            child: Icon(
                              Icons.storefront_outlined,
                              size: 38,
                              color: AppColors.campGreen,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Provider',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentGearCard extends StatelessWidget {
  final GearItem item;

  const _RecentGearCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _DashboardGearImage(
              imageUrl: item.imageUrl,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Rs. ${item.pricePerDay.toStringAsFixed(2)} / day',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.campGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  item.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: item.isAvailable
                  ? const Color(0xFFE2F3E7)
                  : const Color(0xFFFFE5E5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              item.isAvailable
                  ? 'Available'
                  : 'Hidden',
              style: TextStyle(
                color: item.isAvailable
                    ? AppColors.campGreen
                    : Colors.red,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardGearImage extends StatelessWidget {
  final String imageUrl;

  const _DashboardGearImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    return SizedBox(
      width: 72,
      height: 72,
      child: cleanUrl.isEmpty
          ? const ColoredBox(
              color: Color(0xFFDCEFE2),
              child: Center(
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.campGreen,
                ),
              ),
            )
          : Image.network(
              cleanUrl,
              width: 72,
              height: 72,
              fit: BoxFit.cover,

              // This helps Firebase images display on Flutter Web.
              webHtmlElementStrategy:
                  WebHtmlElementStrategy.prefer,

              loadingBuilder: (
                BuildContext context,
                Widget child,
                ImageChunkEvent? loadingProgress,
              ) {
                if (loadingProgress == null) {
                  return child;
                }

                return const ColoredBox(
                  color: Color(0xFFDCEFE2),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                );
              },

              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                debugPrint(
                  'DASHBOARD IMAGE URL: $cleanUrl',
                );
                debugPrint(
                  'DASHBOARD IMAGE ERROR: $error',
                );

                return const ColoredBox(
                  color: Color(0xFFDCEFE2),
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.campGreen,
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 105,
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: AppColors.campGreen,
            size: 22,
          ),

          const SizedBox(height: 7),

          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyRecentGear extends StatelessWidget {
  const _EmptyRecentGear();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 65,
            color: AppColors.campGreen,
          ),

          SizedBox(height: 12),

          Text(
            'No gear added yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Add your first camping item.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  final String message;

  const _DashboardError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 65,
              color: Colors.red,
            ),

            const SizedBox(height: 14),

            const Text(
              'Unable to load dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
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