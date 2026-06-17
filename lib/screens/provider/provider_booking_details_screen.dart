import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';

class ProviderBookingDetailsScreen
    extends StatefulWidget {
  final BookingModel booking;

  const ProviderBookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  State<ProviderBookingDetailsScreen>
  createState() =>
      _ProviderBookingDetailsScreenState();
}

class _ProviderBookingDetailsScreenState
    extends State<ProviderBookingDetailsScreen> {
  final BookingService _bookingService =
  BookingService();

  bool _isProcessing = false;

  Future<void> _updateStatus(
      String status,
      ) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      await _bookingService
          .updateBookingStatus(
        bookingId: widget.booking.id,
        newStatus: status,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Booking ${_statusText(status).toLowerCase()}.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst(
              'Bad state: ',
              '',
            )
                .replaceFirst(
              'Invalid argument(s): ',
              '',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final BookingModel booking =
        widget.booking;

    return Scaffold(
      backgroundColor:
      AppColors.lightBg,
      appBar: AppBar(
        title: const Text(
          'Booking Details',
        ),
        backgroundColor:
        AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding:
                const EdgeInsets.all(
                  16,
                ),
                children: [
                  ClipRRect(
                    borderRadius:
                    BorderRadius.circular(
                      16,
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: _DetailsImage(
                        imageUrl: booking
                            .gearImageUrl,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [
                      Expanded(
                        child: Text(
                          booking.gearName,
                          style:
                          const TextStyle(
                            fontSize: 24,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                      _StatusChip(
                        status:
                        booking.status,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  _SectionCard(
                    title:
                    'Renter Information',
                    children: [
                      _InfoRow(
                        icon:
                        Icons.person_outline,
                        label: 'Name',
                        value: booking
                            .renterName
                            .trim()
                            .isEmpty
                            ? 'CampMate Renter'
                            : booking
                            .renterName,
                      ),
                      _InfoRow(
                        icon:
                        Icons.email_outlined,
                        label: 'Email',
                        value: booking
                            .renterEmail
                            .trim()
                            .isEmpty
                            ? 'Not provided'
                            : booking
                            .renterEmail,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _SectionCard(
                    title:
                    'Booking Information',
                    children: [
                      _InfoRow(
                        icon: Icons
                            .calendar_today_outlined,
                        label: 'Start date',
                        value: _formatDate(
                          booking.startDate,
                        ),
                      ),
                      _InfoRow(
                        icon:
                        Icons.event_outlined,
                        label: 'End date',
                        value: _formatDate(
                          booking.endDate,
                        ),
                      ),
                      _InfoRow(
                        icon: Icons
                            .timelapse_outlined,
                        label: 'Total days',
                        value:
                        booking.totalDays
                            .toString(),
                      ),
                      _InfoRow(
                        icon: Icons
                            .location_on_outlined,
                        label:
                        'Pickup location',
                        value: booking
                            .pickupLocation,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _SectionCard(
                    title: 'Payment Summary',
                    children: [
                      _InfoRow(
                        icon: Icons
                            .payments_outlined,
                        label:
                        'Price per day',
                        value:
                        'Rs. ${booking.pricePerDay.toStringAsFixed(2)}',
                      ),
                      _InfoRow(
                        icon:
                        Icons.receipt_long,
                        label:
                        'Total price',
                        value:
                        'Rs. ${booking.totalPrice.toStringAsFixed(2)}',
                        highlight: true,
                      ),
                    ],
                  ),

                  if (booking.renterNote
                      .trim()
                      .isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: 'Renter Note',
                      children: [
                        Text(
                          booking.renterNote,
                          style:
                          const TextStyle(
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            if (booking.status ==
                BookingStatus.pending ||
                booking.status ==
                    BookingStatus.confirmed)
              Container(
                padding:
                const EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  16,
                ),
                decoration:
                const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color:
                      Color(0x19000000),
                      blurRadius: 10,
                      offset:
                      Offset(0, -2),
                    ),
                  ],
                ),
                child: booking.status ==
                    BookingStatus.pending
                    ? Row(
                  children: [
                    Expanded(
                      child:
                      OutlinedButton.icon(
                        onPressed:
                        _isProcessing
                            ? null
                            : () {
                          _updateStatus(
                            BookingStatus
                                .rejected,
                          );
                        },
                        icon:
                        const Icon(
                          Icons
                              .cancel_outlined,
                        ),
                        label:
                        const Text(
                          'Reject',
                        ),
                        style:
                        OutlinedButton
                            .styleFrom(
                          foregroundColor:
                          Colors.red,
                          minimumSize:
                          const Size(
                            0,
                            50,
                          ),
                          side:
                          const BorderSide(
                            color:
                            Colors.red,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child:
                      ElevatedButton.icon(
                        onPressed:
                        _isProcessing
                            ? null
                            : () {
                          _updateStatus(
                            BookingStatus
                                .confirmed,
                          );
                        },
                        icon:
                        const Icon(
                          Icons
                              .check_circle_outline,
                        ),
                        label:
                        const Text(
                          'Accept',
                        ),
                        style:
                        ElevatedButton
                            .styleFrom(
                          minimumSize:
                          const Size(
                            0,
                            50,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    : ElevatedButton.icon(
                  onPressed:
                  _isProcessing
                      ? null
                      : () {
                    _updateStatus(
                      BookingStatus
                          .completed,
                    );
                  },
                  icon: const Icon(
                    Icons
                        .task_alt_outlined,
                  ),
                  label: Text(
                    _isProcessing
                        ? 'Updating...'
                        : 'Mark as Completed',
                  ),
                  style:
                  ElevatedButton
                      .styleFrom(
                    minimumSize:
                    const Size(
                      double.infinity,
                      50,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(14),
        border: Border.all(
          color:
          AppColors.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight:
              FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color:
            AppColors.campGreen,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style:
              const TextStyle(
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign:
              TextAlign.right,
              style: TextStyle(
                color: highlight
                    ? AppColors
                    .campGreen
                    : Colors.black87,
                fontWeight: highlight
                    ? FontWeight.bold
                    : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsImage extends StatelessWidget {
  final String imageUrl;

  const _DetailsImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl =
    imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons
                .inventory_2_outlined,
            size: 70,
            color:
            AppColors.campGreen,
          ),
        ),
      );
    }

    return Image.network(
      cleanUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy:
      WebHtmlElementStrategy.prefer,
      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(
            child: Icon(
              Icons
                  .broken_image_outlined,
              size: 60,
              color:
              AppColors.campGreen,
            ),
          ),
        );
      },
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;

    switch (status) {
      case BookingStatus.confirmed:
        background =
        const Color(0xFFE2F3E7);
        foreground =
            AppColors.campGreen;
        break;
      case BookingStatus.completed:
        background =
        const Color(0xFFE3F2FD);
        foreground = Colors.blue;
        break;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        background =
        const Color(0xFFFFE5E5);
        foreground = Colors.red;
        break;
      case BookingStatus.pending:
      default:
        background =
        const Color(0xFFFFF3CD);
        foreground =
            Colors.orange.shade800;
    }

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        _statusText(status),
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

String _statusText(String status) {
  switch (status) {
    case BookingStatus.confirmed:
      return 'Confirmed';
    case BookingStatus.completed:
      return 'Completed';
    case BookingStatus.rejected:
      return 'Rejected';
    case BookingStatus.cancelled:
      return 'Cancelled';
    case BookingStatus.pending:
    default:
      return 'Pending';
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
