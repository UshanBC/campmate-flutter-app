import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class ProviderHome extends StatelessWidget {
  const ProviderHome({super.key});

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
        title: const Text('Provider Home'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: const Center(
        child: Text(
          'Welcome Camping Item Provider',
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}