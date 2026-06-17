import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/review_model.dart';
import '../../services/review_service.dart';

class GearReviewsScreen extends StatelessWidget {
  final String gearId;
  final String gearName;

  const GearReviewsScreen({
    super.key,
    required this.gearId,
    required this.gearName,
  });

  @override
  Widget build(BuildContext context) {
    final ReviewService service = ReviewService();

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Reviews'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ReviewModel>>(
        stream: service.getGearReviews(gearId),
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

          final List<ReviewModel> reviews = snapshot.data!;

          if (reviews.isEmpty) {
            return const Center(
              child: Text('No reviews yet.'),
            );
          }

          final double average =
              reviews.fold<double>(
                    0,
                    (sum, review) => sum + review.rating,
                  ) /
                  reviews.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.borderColor,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      gearName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      average.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: AppColors.campGreen,
                      ),
                    ),
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 30,
                    ),
                    Text(
                      '${reviews.length} review${reviews.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...reviews.map(
                (review) => _ReviewCard(review: review),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewCard({
    required this.review,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFDCEFE2),
                child: Icon(
                  Icons.person,
                  color: AppColors.campGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.renterName.trim().isEmpty
                      ? 'CampMate Renter'
                      : review.renterName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 18,
                  ),
                  const SizedBox(width: 3),
                  Text(review.rating.toStringAsFixed(1)),
                ],
              ),
            ],
          ),
          if (review.comment.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
