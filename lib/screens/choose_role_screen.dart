import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/auth_service.dart';

class ChooseRoleScreen extends StatefulWidget {
  const ChooseRoleScreen({super.key});

  @override
  State<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends State<ChooseRoleScreen> {
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  List<String> _roles = [];

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  Future<void> _loadRoles() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    final List<String> roles = await _authService.getUserRoles(user.uid);

    if (!mounted) return;

    setState(() {
      _roles = roles;
      _isLoading = false;
    });
  }

  Future<void> _continueAs(String role) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    await _authService.setActiveRole(user.uid, role);

    if (!mounted) return;

    if (role == 'superadmin') {
      Navigator.pushReplacementNamed(context, '/admin');
    } else if (role == 'provider') {
      Navigator.pushReplacementNamed(context, '/provider');
    } else if (role == 'renter') {
      Navigator.pushReplacementNamed(context, '/renter');
    }
  }

  Widget _roleButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required String role,
  }) {
    if (!_roles.contains(role)) {
      return const SizedBox.shrink();
    }

    return Card(
      color: Colors.white,
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.campGreen,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: () => _continueAs(role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Choose Role'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Continue as',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select how you want to use CampMate',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 30),

                  _roleButton(
                    title: 'Renter',
                    subtitle: 'Browse and rent camping items',
                    icon: Icons.person_outline,
                    role: 'renter',
                  ),

                  _roleButton(
                    title: 'Camping Item Provider',
                    subtitle: 'Add and manage camping rental items',
                    icon: Icons.inventory_2_outlined,
                    role: 'provider',
                  ),

                  _roleButton(
                    title: 'Super Admin',
                    subtitle: 'Manage the whole system',
                    icon: Icons.admin_panel_settings_outlined,
                    role: 'superadmin',
                  ),
                ],
              ),
            ),
    );
  }
}