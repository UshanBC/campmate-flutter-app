import 'package:flutter/material.dart';
import '../../../services/admin_service.dart';

class ManageUsersPage extends StatelessWidget {
  const ManageUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.collectionStream('users'),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final users = snapshot.data!;
        if (users.isEmpty) return const Center(child: Text('No users found.'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: users.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final user = users[i];
            final roles = user['roles'] is List
                ? (user['roles'] as List).join(', ')
                : 'No role';
            final suspended = user['isSuspended'] == true;
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                title: Text(
                  (user['fullName'] ?? user['name'] ?? 'Unnamed User')
                      .toString(),
                ),
                subtitle: Text(
                  '${user['email'] ?? ''}\n$roles${suspended ? '\nSuspended' : ''}',
                ),
                isThreeLine: true,
                trailing: Switch(
                  value: !suspended,
                  onChanged: (active) async {
                    try {
                      await service.setUserSuspended(
                        user['id'].toString(),
                        !active,
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text('$e')));
                      }
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
