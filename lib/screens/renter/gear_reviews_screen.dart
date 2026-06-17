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
        title: const Text('Ratings and Reviews'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ReviewModel>>(
        stream: service.getGearReviews(gearId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ReviewsError(
              message: snapshot.error.toString(),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final List<ReviewModel> reviews =
              snapshot.data ?? [];

          if (reviews.isEmpty) {
            return _EmptyReviews(gearName: gearName);
          }

          final double averageRating =
              reviews.fold<double>(
                    0,
                    (sum, review) => sum + review.rating,
                  ) /
                  reviews.length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ReviewSummaryCard(
                gearName: gearName,
                averageRating: averageRating,
                reviewCount: reviews.length,
              ),
              const SizedBox(height: 16),
              const Text(
                'All Reviews',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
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

class _ReviewSummaryCard extends StatelessWidget {
  final String gearName;
  final double averageRating;
  final int reviewCount;

  const _ReviewSummaryCard({
    required this.gearName,
    required this.averageRating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            averageRating.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.bold,
              color: AppColors.campGreen,
            ),
          ),
          const SizedBox(height: 6),
          _StarDisplay(
            rating: averageRating,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            '$reviewCount review${reviewCount == 1 ? '' : 's'}',
            style: const TextStyle(
              color: Colors.black54,
            ),
          ),
        ],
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFDCEFE2),
                child: Icon(
                  Icons.person,
                  color: AppColors.campGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.renterName.trim().isEmpty
                          ? 'CampMate Renter'
                          : review.renterName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _StarDisplay(
                      rating: review.rating,
                      size: 18,
                    ),
                  ],
                ),
              ),
              Text(
                review.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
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
          if (review.createdAt != null) ...[
            const SizedBox(height: 10),
            Text(
              _formatDate(review.createdAt!),
              style: const TextStyle(
                color: Colors.black45,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StarDisplay extends StatelessWidget {
  final double rating;
  final double size;

  const _StarDisplay({
    required this.rating,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final double starNumber = index + 1.0;

        final IconData icon = rating >= starNumber
            ? Icons.star
            : rating >= starNumber - 0.5
                ? Icons.star_half
                : Icons.star_border;

        return Icon(
          icon,
          size: size,
          color: Colors.amber,
        );
      }),
    );
  }
}

class _EmptyReviews extends StatelessWidget {
  final String gearName;

  const _EmptyReviews({
    required this.gearName,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.rate_review_outlined,
              size: 85,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Reviews Yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No renter has reviewed "$gearName" yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewsError extends StatelessWidget {
  final String message;

  const _ReviewsError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: Colors.red,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load reviews',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const List<String> months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
