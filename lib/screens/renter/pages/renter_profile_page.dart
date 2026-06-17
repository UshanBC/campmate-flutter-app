import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/auth_service.dart';

class RenterProfilePage extends StatelessWidget {
  const RenterProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: const Color(0xFFDCEFE2),
            backgroundImage:
                user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
            child: user?.photoURL == null
                ? const Icon(
                    Icons.person,
                    size: 55,
                    color: AppColors.campGreen,
                  )
                : null,
          ),

          const SizedBox(height: 14),

          Text(
            user?.displayName?.isNotEmpty == true
                ? user!.displayName!
                : 'CampMate User',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            user?.email ?? '',
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFDCEFE2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Renter',
              style: TextStyle(
                color: AppColors.campGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 28),

          const Row(
            children: [
              Expanded(
                child: _ProfileStat(
                  value: '0',
                  label: 'Bookings',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _ProfileStat(
                  value: '0.0',
                  label: 'Rating',
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _ProfileStat(
                  value: '0',
                  label: 'Reviews',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          _profileOption(
            icon: Icons.edit_outlined,
            title: 'Edit Profile',
            onTap: () {},
          ),

          _profileOption(
            icon: Icons.history,
            title: 'Booking History',
            onTap: () {},
          ),

          _profileOption(
            icon: Icons.swap_horiz,
            title: 'Switch Role',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/choose-role',
              );
            },
          ),

          _profileOption(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () {},
          ),

          _profileOption(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              minimumSize: const Size(
                double.infinity,
                50,
              ),
              side: const BorderSide(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: AppColors.campGreen,
        ),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 17,
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
