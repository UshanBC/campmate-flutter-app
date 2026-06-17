import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/review_service.dart';

class AddReviewScreen extends StatefulWidget {
  final BookingModel booking;

  const AddReviewScreen({
    super.key,
    required this.booking,
  });

  @override
  State<AddReviewScreen> createState() =>
      _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final ReviewService _reviewService = ReviewService();
  final TextEditingController _commentController =
      TextEditingController();

  int _rating = 5;
  bool _saving = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _saving = true;
    });

    try {
      await _reviewService.addReview(
        booking: widget.booking,
        rating: _rating.toDouble(),
        comment: _commentController.text,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst('Bad state: ', '')
                .replaceFirst('Invalid argument(s): ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Add Review'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            widget.booking.gearName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'How was your rental experience?',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 26),
          Center(
            child: Wrap(
              spacing: 4,
              children: List.generate(5, (index) {
                final int star = index + 1;

                return IconButton(
                  onPressed: () {
                    setState(() {
                      _rating = star;
                    });
                  },
                  iconSize: 42,
                  icon: Icon(
                    star <= _rating
                        ? Icons.star
                        : Icons.star_border,
                    color: Colors.amber,
                  ),
                );
              }),
            ),
          ),
          Center(
            child: Text(
              '$_rating / 5',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _commentController,
            minLines: 4,
            maxLines: 7,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Comment (optional)',
              hintText:
                  'Write about the gear and provider experience.',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.rate_review_outlined),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(
              _saving ? 'Submitting...' : 'Submit Review',
            ),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
        ],
      ),
    );
  }
}
