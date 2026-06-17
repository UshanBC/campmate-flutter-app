import 'package:flutter/material.dart';
import '../../../services/admin_service.dart';

class ManageBookingsPage extends StatelessWidget {
  const ManageBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();
    const statuses = ['pending', 'confirmed', 'rejected', 'completed', 'cancelled'];
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.collectionStream('bookings'),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final bookings = snapshot.data!;
        if (bookings.isEmpty) return const Center(child: Text('No bookings found.'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: bookings.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final b = bookings[i];
            final status = (b['status'] ?? 'pending').toString();
            return Card(
              child: ListTile(
                title: Text((b['gearName'] ?? 'Unknown Gear').toString()),
                subtitle: Text('Renter: ${b['renterName'] ?? 'Unknown'}\nProvider: ${b['providerName'] ?? 'Unknown'}\nTotal: Rs. ${b['totalPrice'] ?? 0}'),
                isThreeLine: true,
                trailing: DropdownButton<String>(
                  value: statuses.contains(status) ? status : 'pending',
                  items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      service.updateBookingStatus(b['id'].toString(), value);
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
