import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../services/review_service.dart';
import 'add_review_screen.dart';

class RenterBookingDetailsScreen extends StatefulWidget {
  final BookingModel booking;

  const RenterBookingDetailsScreen({super.key, required this.booking});

  @override
  State<RenterBookingDetailsScreen> createState() =>
      _RenterBookingDetailsScreenState();
}

class _RenterBookingDetailsScreenState
    extends State<RenterBookingDetailsScreen> {
  final BookingService _bookingService = BookingService();
  final ReviewService _reviewService = ReviewService();

  bool _processing = false;

  Future<void> _cancel() async {
    setState(() => _processing = true);

    try {
      await _bookingService.cancelBooking(widget.booking.id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Booking cancelled.')));

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _openReview() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddReviewScreen(booking: widget.booking),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final BookingModel booking = widget.booking;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Booking Details'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            booking.gearName,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Status: ${booking.status}',
            style: const TextStyle(
              color: AppColors.campGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          _InfoCard(
            children: [
              _InfoRow(label: 'Provider', value: booking.providerName),
              _InfoRow(
                label: 'Start date',
                value: _formatDate(booking.startDate),
              ),
              _InfoRow(label: 'End date', value: _formatDate(booking.endDate)),
              _InfoRow(
                label: 'Total days',
                value: booking.totalDays.toString(),
              ),
              _InfoRow(label: 'Pickup location', value: booking.pickupLocation),
              _InfoRow(
                label: 'Total price',
                value: 'Rs. ${booking.totalPrice.toStringAsFixed(2)}',
                highlight: true,
              ),
            ],
          ),
          if (booking.renterNote.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _InfoCard(
              children: [
                const Text(
                  'Your Note',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(booking.renterNote),
              ],
            ),
          ],
          const SizedBox(height: 18),
          if (booking.status == BookingStatus.pending)
            OutlinedButton.icon(
              onPressed: _processing ? null : _cancel,
              icon: const Icon(Icons.cancel_outlined),
              label: Text(_processing ? 'Cancelling...' : 'Cancel Booking'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          if (booking.status == BookingStatus.completed)
            FutureBuilder<bool>(
              future: _reviewService.hasReviewedBooking(booking.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final bool reviewed = snapshot.data!;

                return ElevatedButton.icon(
                  onPressed: reviewed ? null : _openReview,
                  icon: Icon(
                    reviewed
                        ? Icons.check_circle_outline
                        : Icons.rate_review_outlined,
                  ),
                  label: Text(reviewed ? 'Review Submitted' : 'Add Review'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;

  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: highlight ? AppColors.campGreen : Colors.black87,
                fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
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
