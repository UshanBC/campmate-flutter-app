import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';
import 'manage_camping_spots_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  void _openCampingSpots(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ManageCampingSpotsPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, int>>(
      stream: AdminService().dashboardCounts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _DashboardError(
            message: snapshot.error.toString(),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.campGreen,
            ),
          );
        }

        final counts = snapshot.data!;

        final users = counts['users'] ?? 0;
        final renters = counts['renters'] ?? 0;
        final providers = counts['providers'] ?? 0;
        final gear = counts['gear'] ?? 0;
        final bookings = counts['bookings'] ?? 0;
        final campingSpots =
            counts['campingSpots'] ?? 0;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            14,
            12,
            14,
            28,
          ),
          children: [
            // Welcome card
            const _AdminWelcomeCard(),

            const SizedBox(height: 12),

            // Main statistics
            Row(
              children: [
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.people_outline,
                    value: users,
                    label: 'Users',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.inventory_2_outlined,
                    value: gear,
                    label: 'Gear',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStatCard(
                    icon:
                        Icons.calendar_month_outlined,
                    value: bookings,
                    label: 'Bookings',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const _SectionTitle(
              icon: Icons.settings_outlined,
              title: 'Quick Management',
            ),

            const SizedBox(height: 9),

            // Main camping spot action
            _CampingSpotsActionCard(
              count: campingSpots,
              onTap: () =>
                  _openCampingSpots(context),
            ),

            const SizedBox(height: 20),

            const _SectionTitle(
              icon: Icons.analytics_outlined,
              title: 'Platform Summary',
            ),

            const SizedBox(height: 9),

            // Additional platform information
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.borderColor,
                ),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    icon: Icons.hiking_outlined,
                    title: 'Renters',
                    subtitle:
                        'Registered renter accounts',
                    value: renters,
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
                  ),
                  _SummaryRow(
                    icon: Icons.storefront_outlined,
                    title: 'Providers',
                    subtitle:
                        'Registered gear providers',
                    value: providers,
                  ),
                  const Divider(
                    height: 1,
                    indent: 62,
                  ),
                  _SummaryRow(
                    icon: Icons.landscape_outlined,
                    title: 'Camping Spots',
                    subtitle:
                        'Camping locations available',
                    value: campingSpots,
                    onTap: () =>
                        _openCampingSpots(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ======================================================
// WELCOME CARD
// ======================================================

class _AdminWelcomeCard extends StatelessWidget {
  const _AdminWelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.campGreen,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Manage your CampMate platform',
                  style: TextStyle(
                    color: Color(0xFFDCEFE2),
                    fontSize: 12,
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

// ======================================================
// SMALL STATISTIC CARDS
// ======================================================

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _MiniStatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 98,
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 21,
            color: AppColors.campGreen,
          ),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: const TextStyle(
              color: Color(0xFF1B1B1B),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// SECTION TITLE
// ======================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: AppColors.campGreen,
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1B1B1B),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ======================================================
// CAMPING SPOT MAIN ACTION
// ======================================================

class _CampingSpotsActionCard
    extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _CampingSpotsActionCard({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.campGreen,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEFE2),
                  borderRadius:
                      BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.landscape_outlined,
                  color: AppColors.campGreen,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Manage Camping Spots',
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF1B1B1B),
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$count camping spots available',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Add, edit, show or hide locations',
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.campGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 17,
                color: AppColors.campGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// PLATFORM SUMMARY ROW
// ======================================================

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int value;
  final VoidCallback? onTap;

  const _SummaryRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEFE2),
                  borderRadius:
                      BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppColors.campGreen,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1B1B1B),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$value',
                style: const TextStyle(
                  color: Color(0xFF1B1B1B),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Colors.black45,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// ERROR DISPLAY
// ======================================================

class _DashboardError extends StatelessWidget {
  final String message;

  const _DashboardError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red,
            ),
            const SizedBox(height: 10),
            const Text(
              'Unable to load dashboard',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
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