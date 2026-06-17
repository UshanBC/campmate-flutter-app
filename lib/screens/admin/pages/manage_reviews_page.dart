import 'package:flutter/material.dart';
import '../../../services/admin_service.dart';

class ManageReviewsPage extends StatelessWidget {
  const ManageReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AdminService();
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: service.collectionStream('reviews'),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final reviews = snapshot.data!;
        if (reviews.isEmpty) return const Center(child: Text('No reviews found.'));
        return ListView.separated(
          padding: const EdgeInsets.all(12),
          itemCount: reviews.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final r = reviews[i];
            return Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${r['rating'] ?? 0}')),
                title: Text((r['renterName'] ?? 'CampMate Renter').toString()),
                subtitle: Text((r['comment'] ?? 'No comment').toString()),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => service.deleteReview(r['id'].toString()),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
