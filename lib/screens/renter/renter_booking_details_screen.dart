import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';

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

  bool _isCancelling = false;

  Future<void> _cancelBooking() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel booking'),
          content: const Text(
            'Only pending bookings can be cancelled. Continue?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('No'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Cancel Booking'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isCancelling = true;
    });

    try {
      await _bookingService.cancelBooking(widget.booking.id);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Booking cancelled.')));

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCancelling = false;
        });
      }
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
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: _BookingDetailsImage(
                        imageUrl: booking.gearImageUrl,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          booking.gearName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      _DetailsStatusBadge(status: booking.status),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _DetailsSection(
                    title: 'Booking Information',
                    children: [
                      _DetailsRow(
                        icon: Icons.storefront_outlined,
                        label: 'Provider',
                        value: booking.providerName.trim().isEmpty
                            ? 'CampMate Provider'
                            : booking.providerName,
                      ),
                      _DetailsRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Start date',
                        value: _formatDate(booking.startDate),
                      ),
                      _DetailsRow(
                        icon: Icons.event_outlined,
                        label: 'End date',
                        value: _formatDate(booking.endDate),
                      ),
                      _DetailsRow(
                        icon: Icons.timelapse_outlined,
                        label: 'Total days',
                        value: booking.totalDays.toString(),
                      ),
                      _DetailsRow(
                        icon: Icons.location_on_outlined,
                        label: 'Pickup location',
                        value: booking.pickupLocation,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _DetailsSection(
                    title: 'Price Summary',
                    children: [
                      _DetailsRow(
                        icon: Icons.payments_outlined,
                        label: 'Price per day',
                        value: 'Rs. ${booking.pricePerDay.toStringAsFixed(2)}',
                      ),
                      _DetailsRow(
                        icon: Icons.receipt_long,
                        label: 'Total price',
                        value: 'Rs. ${booking.totalPrice.toStringAsFixed(2)}',
                        highlight: true,
                      ),
                    ],
                  ),

                  if (booking.renterNote.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _DetailsSection(
                      title: 'Your Note',
                      children: [
                        Text(
                          booking.renterNote,
                          style: const TextStyle(height: 1.5),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            if (booking.status == BookingStatus.pending)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x19000000),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: OutlinedButton.icon(
                  onPressed: _isCancelling ? null : _cancelBooking,
                  icon: _isCancelling
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cancel_outlined),
                  label: Text(
                    _isCancelling ? 'Cancelling...' : 'Cancel Booking',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    minimumSize: const Size(double.infinity, 50),
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _DetailsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _DetailsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _DetailsRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.campGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          const SizedBox(width: 10),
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

class _BookingDetailsImage extends StatelessWidget {
  final String imageUrl;

  const _BookingDetailsImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            size: 70,
            color: AppColors.campGreen,
          ),
        ),
      );
    }

    return Image.network(
      cleanUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 60,
              color: AppColors.campGreen,
            ),
          ),
        );
      },
    );
  }
}

class _DetailsStatusBadge extends StatelessWidget {
  final String status;

  const _DetailsStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;
    String label;

    switch (status) {
      case BookingStatus.confirmed:
        background = const Color(0xFFE2F3E7);
        foreground = AppColors.campGreen;
        label = 'Confirmed';
        break;
      case BookingStatus.completed:
        background = const Color(0xFFE3F2FD);
        foreground = Colors.blue;
        label = 'Completed';
        break;
      case BookingStatus.cancelled:
        background = const Color(0xFFFFE5E5);
        foreground = Colors.red;
        label = 'Cancelled';
        break;
      case BookingStatus.rejected:
        background = const Color(0xFFFFE5E5);
        foreground = Colors.red;
        label = 'Rejected';
        break;
      case BookingStatus.pending:
      default:
        background = const Color(0xFFFFF3CD);
        foreground = Colors.orange.shade800;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.bold,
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
