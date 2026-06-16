import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/auth_service.dart';

class ProviderProfilePage extends StatelessWidget {
  const ProviderProfilePage({super.key});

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
                    Icons.storefront,
                    size: 50,
                    color: AppColors.campGreen,
                  )
                : null,
          ),

          const SizedBox(height: 14),

          Text(
            user?.displayName?.isNotEmpty == true
                ? user!.displayName!
                : 'Camping Gear Provider',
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
              'Camping Item Provider',
              style: TextStyle(
                color: AppColors.campGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 28),

          _profileOption(
            icon: Icons.edit_outlined,
            title: 'Edit Provider Profile',
            onTap: () {},
          ),

          _profileOption(
            icon: Icons.inventory_2_outlined,
            title: 'Manage Gear',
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
            icon: Icons.star_outline,
            title: 'My Reviews',
            onTap: () {},
          ),

          _profileOption(
            icon: Icons.settings_outlined,
            title: 'Settings',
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
