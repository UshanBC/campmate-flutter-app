import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/booking_model.dart';
import '../../../services/booking_service.dart';
import '../renter_booking_details_screen.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final BookingService _bookingService = BookingService();

  void _openDetails(BookingModel booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RenterBookingDetailsScreen(booking: booking),
      ),
    );
  }

  Future<void> _cancelBooking(BookingModel booking) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel booking'),
          content: Text(
            'Are you sure you want to cancel the booking for "${booking.gearName}"?',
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
              child: const Text('Yes, cancel'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _bookingService.cancelBooking(booking.id);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Booking cancelled.')));
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BookingModel>>(
      stream: _bookingService.getRenterBookings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _BookingError(message: snapshot.error.toString());
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<BookingModel> bookings = snapshot.data ?? [];

        final List<BookingModel> upcoming = bookings.where((booking) {
          return booking.status == BookingStatus.pending ||
              booking.status == BookingStatus.confirmed;
        }).toList();

        final List<BookingModel> completed = bookings.where((booking) {
          return booking.status == BookingStatus.completed;
        }).toList();

        final List<BookingModel> closed = bookings.where((booking) {
          return booking.status == BookingStatus.cancelled ||
              booking.status == BookingStatus.rejected;
        }).toList();

        return DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Material(
                color: Colors.white,
                child: TabBar(
                  labelColor: AppColors.campGreen,
                  unselectedLabelColor: Colors.black54,
                  indicatorColor: AppColors.campGreen,
                  tabs: [
                    Tab(text: 'Upcoming (${upcoming.length})'),
                    Tab(text: 'Completed (${completed.length})'),
                    Tab(text: 'Closed (${closed.length})'),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _BookingList(
                      bookings: upcoming,
                      emptyTitle: 'No upcoming bookings',
                      emptyMessage:
                          'Pending and confirmed bookings will appear here.',
                      onOpenDetails: _openDetails,
                      onCancel: _cancelBooking,
                    ),
                    _BookingList(
                      bookings: completed,
                      emptyTitle: 'No completed bookings',
                      emptyMessage: 'Completed rentals will appear here.',
                      onOpenDetails: _openDetails,
                      onCancel: _cancelBooking,
                    ),
                    _BookingList(
                      bookings: closed,
                      emptyTitle: 'No cancelled or rejected bookings',
                      emptyMessage:
                          'Cancelled and rejected requests will appear here.',
                      onOpenDetails: _openDetails,
                      onCancel: _cancelBooking,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<BookingModel> onOpenDetails;
  final ValueChanged<BookingModel> onCancel;

  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onOpenDetails,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return _EmptyBookings(title: emptyTitle, message: emptyMessage);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: bookings.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 12);
      },
      itemBuilder: (context, index) {
        final BookingModel booking = bookings[index];

        return _BookingCard(
          booking: booking,
          onTap: () {
            onOpenDetails(booking);
          },
          onCancel: booking.status == BookingStatus.pending
              ? () {
                  onCancel(booking);
                }
              : null,
        );
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  const _BookingCard({
    required this.booking,
    required this.onTap,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                    ),
                    child: SizedBox(
                      width: 108,
                      height: 112,
                      child: _BookingImage(imageUrl: booking.gearImageUrl),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  booking.gearName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _StatusBadge(status: booking.status),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            booking.providerName.trim().isEmpty
                                ? 'CampMate Provider'
                                : booking.providerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_formatDate(booking.startDate)} - ${_formatDate(booking.endDate)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Rs. ${booking.totalPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.campGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onTap,
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        label: const Text('View Details'),
                      ),
                    ),
                    if (onCancel != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.cancel_outlined, size: 18),
                          label: const Text('Cancel'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingImage extends StatelessWidget {
  final String imageUrl;

  const _BookingImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            size: 45,
            color: AppColors.campGreen,
          ),
        ),
      );
    }

    return Image.network(
      cleanUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: AppColors.campGreen,
            ),
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    String label;

    switch (status) {
      case BookingStatus.confirmed:
        backgroundColor = const Color(0xFFE2F3E7);
        foregroundColor = AppColors.campGreen;
        label = 'Confirmed';
        break;
      case BookingStatus.completed:
        backgroundColor = const Color(0xFFE3F2FD);
        foregroundColor = Colors.blue;
        label = 'Completed';
        break;
      case BookingStatus.cancelled:
        backgroundColor = const Color(0xFFFFE5E5);
        foregroundColor = Colors.red;
        label = 'Cancelled';
        break;
      case BookingStatus.rejected:
        backgroundColor = const Color(0xFFFFE5E5);
        foregroundColor = Colors.red;
        label = 'Rejected';
        break;
      case BookingStatus.pending:
      default:
        backgroundColor = const Color(0xFFFFF3CD);
        foregroundColor = Colors.orange.shade800;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foregroundColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyBookings({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 85,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingError extends StatelessWidget {
  final String message;

  const _BookingError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.red),
            const SizedBox(height: 14),
            const Text(
              'Unable to load bookings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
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
