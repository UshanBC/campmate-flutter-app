import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/user_profile.dart';
import '../../../services/profile_service.dart';
import '../edit_provider_profile_screen.dart';
import '../provider_location_picker_screen.dart';

class ProviderProfilePage extends StatelessWidget {
  const ProviderProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileService service = ProfileService();

    return StreamBuilder<UserProfile>(
      stream: service.getCurrentProfile(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(snapshot.error.toString()),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final UserProfile profile = snapshot.data!;

        return ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Center(
              child: Container(
                width: 116,
                height: 116,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCEFE2),
                  shape: BoxShape.circle,
                ),
                child: profile.profileImageUrl.trim().isEmpty
                    ? const Icon(
                        Icons.storefront_outlined,
                        size: 58,
                        color: AppColors.campGreen,
                      )
                    : Image.network(
                        profile.profileImageUrl.trim(),
                        fit: BoxFit.cover,
                        webHtmlElementStrategy:
                            WebHtmlElementStrategy.prefer,
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return const Icon(
                            Icons.storefront_outlined,
                            size: 58,
                            color: AppColors.campGreen,
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              profile.businessName.trim().isNotEmpty
                  ? profile.businessName
                  : profile.fullName.trim().isNotEmpty
                      ? profile.fullName
                      : 'CampMate Provider',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              profile.email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 22),
            _ProviderProfileTile(
              icon: Icons.person_outline,
              title: 'Owner',
              value: profile.fullName.trim().isEmpty
                  ? 'Not added'
                  : profile.fullName,
            ),
            _ProviderProfileTile(
              icon: Icons.phone_outlined,
              title: 'Phone',
              value: profile.phone.trim().isEmpty
                  ? 'Not added'
                  : profile.phone,
            ),
            _ProviderProfileTile(
              icon: Icons.location_on_outlined,
              title: 'Business location',
              value: profile.businessLocation.trim().isEmpty
                  ? 'Not added'
                  : profile.businessLocation,
            ),
            _ProviderProfileTile(
              icon: Icons.map_outlined,
              title: 'Map location',
              value: profile.hasBusinessCoordinates
                  ? '${profile.businessLatitude.toStringAsFixed(5)}, '
                      '${profile.businessLongitude.toStringAsFixed(5)}'
                  : 'Not selected',
            ),
            _ProviderProfileTile(
              icon: Icons.description_outlined,
              title: 'Description',
              value:
                  profile.businessDescription.trim().isEmpty
                      ? 'Not added'
                      : profile.businessDescription,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EditProviderProfileScreen(
                      profile: profile,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text(
                'Edit Provider Profile',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ProviderLocationPickerScreen(
                      profile: profile,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(
                profile.hasBusinessCoordinates
                    ? 'Change Map Location'
                    : 'Set Map Location',
              ),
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

class _ProviderProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProviderProfileTile({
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
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.campGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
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
