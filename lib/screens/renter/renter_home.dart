import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class RenterHome extends StatelessWidget {
  const RenterHome({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService().logout();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Renter Home'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Welcome Items Renting User',
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}