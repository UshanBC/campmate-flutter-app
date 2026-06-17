import 'package:flutter/material.dart';
import '../../../services/admin_service.dart';

class ManageGearPage extends StatelessWidget {
  const ManageGearPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.collectionStream('gear'),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final items = snapshot.data!;
        if (items.isEmpty) return const Center(child: Text('No gear found.'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final item = items[i];
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.inventory_2_outlined)),
                title: Text((item['name'] ?? 'Unnamed Gear').toString()),
                subtitle: Text('${item['providerName'] ?? 'Unknown Provider'}\nRs. ${item['pricePerDay'] ?? 0} / day'),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: const Text('Delete gear'),
                        content: const Text('Delete this listing permanently?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete')),
                        ],
                      ),
                    );
                    if (ok == true) await service.deleteGear(item['id'].toString());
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
