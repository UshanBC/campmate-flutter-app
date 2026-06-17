import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/user_profile.dart';
import '../../../services/profile_service.dart';
import '../edit_renter_profile_screen.dart';

class RenterProfilePage extends StatelessWidget {
  const RenterProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileService service = ProfileService();

    return StreamBuilder<UserProfile>(
      stream: service.getCurrentProfile(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final UserProfile profile = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Center(
              child: CircleAvatar(
                radius: 58,
                backgroundColor: const Color(0xFFDCEFE2),
                backgroundImage: profile.profileImageUrl.trim().isNotEmpty
                    ? NetworkImage(profile.profileImageUrl.trim())
                    : null,
                child: profile.profileImageUrl.trim().isEmpty
                    ? const Icon(
                        Icons.person,
                        size: 60,
                        color: AppColors.campGreen,
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              profile.fullName.trim().isEmpty
                  ? 'CampMate Renter'
                  : profile.fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              profile.email,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 22),
            _ProfileTile(
              icon: Icons.phone_outlined,
              title: 'Phone',
              value: profile.phone.trim().isEmpty ? 'Not added' : profile.phone,
            ),
            _ProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Address',
              value: profile.address.trim().isEmpty
                  ? 'Not added'
                  : profile.address,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EditRenterProfileScreen(profile: profile),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();

                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              },
              icon: const Icon(Icons.logout),
              label: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.campGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
                const SizedBox(height: 3),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
