import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/booking_model.dart';
import '../../../services/booking_service.dart';
import '../provider_booking_details_screen.dart';

class ProviderBookingsPage extends StatefulWidget {
  const ProviderBookingsPage({super.key});

  @override
  State<ProviderBookingsPage> createState() =>
      _ProviderBookingsPageState();
}

class _ProviderBookingsPageState
    extends State<ProviderBookingsPage> {
  final BookingService _bookingService =
  BookingService();

  void _openDetails(BookingModel booking) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProviderBookingDetailsScreen(
              booking: booking,
            ),
      ),
    );
  }

  Future<void> _confirmBooking(
      BookingModel booking,
      ) async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Confirm booking',
          ),
          content: Text(
            'Accept the booking request for "${booking.gearName}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _runAction(
      action: () {
        return _bookingService.confirmBooking(
          booking.id,
        );
      },
      successMessage:
      'Booking confirmed.',
    );
  }

  Future<void> _rejectBooking(
      BookingModel booking,
      ) async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Reject booking',
          ),
          content: Text(
            'Reject the booking request for "${booking.gearName}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor:
                Colors.red,
              ),
              child: const Text('Reject'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _runAction(
      action: () {
        return _bookingService.rejectBooking(
          booking.id,
        );
      },
      successMessage:
      'Booking rejected.',
    );
  }

  Future<void> _completeBooking(
      BookingModel booking,
      ) async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Complete booking',
          ),
          content: Text(
            'Mark "${booking.gearName}" as completed?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Mark Completed',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _runAction(
      action: () {
        return _bookingService.completeBooking(
          booking.id,
        );
      },
      successMessage:
      'Booking marked as completed.',
    );
  }

  Future<void> _runAction({
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    try {
      await action();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(successMessage),
        ),
      );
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BookingModel>>(
      stream:
      _bookingService.getProviderBookings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ProviderBookingError(
            message:
            snapshot.error.toString(),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child:
            CircularProgressIndicator(),
          );
        }

        final List<BookingModel> bookings =
            snapshot.data ?? [];

        final List<BookingModel> pending =
        bookings.where((booking) {
          return booking.status ==
              BookingStatus.pending;
        }).toList();

        final List<BookingModel> confirmed =
        bookings.where((booking) {
          return booking.status ==
              BookingStatus.confirmed;
        }).toList();

        final List<BookingModel> history =
        bookings.where((booking) {
          return booking.status ==
              BookingStatus.completed ||
              booking.status ==
                  BookingStatus.rejected ||
              booking.status ==
                  BookingStatus.cancelled;
        }).toList();

        return DefaultTabController(
          length: 3,
          child: Column(
            children: [
              Material(
                color: Colors.white,
                child: TabBar(
                  isScrollable: true,
                  labelColor:
                  AppColors.campGreen,
                  unselectedLabelColor:
                  Colors.black54,
                  indicatorColor:
                  AppColors.campGreen,
                  tabs: [
                    Tab(
                      text:
                      'Requests (${pending.length})',
                    ),
                    Tab(
                      text:
                      'Confirmed (${confirmed.length})',
                    ),
                    Tab(
                      text:
                      'History (${history.length})',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _ProviderBookingList(
                      bookings: pending,
                      emptyTitle:
                      'No booking requests',
                      emptyMessage:
                      'New renter requests will appear here.',
                      onOpenDetails:
                      _openDetails,
                      onConfirm:
                      _confirmBooking,
                      onReject:
                      _rejectBooking,
                      onComplete:
                      _completeBooking,
                    ),
                    _ProviderBookingList(
                      bookings: confirmed,
                      emptyTitle:
                      'No confirmed bookings',
                      emptyMessage:
                      'Accepted bookings will appear here.',
                      onOpenDetails:
                      _openDetails,
                      onConfirm:
                      _confirmBooking,
                      onReject:
                      _rejectBooking,
                      onComplete:
                      _completeBooking,
                    ),
                    _ProviderBookingList(
                      bookings: history,
                      emptyTitle:
                      'No booking history',
                      emptyMessage:
                      'Completed, rejected and cancelled bookings will appear here.',
                      onOpenDetails:
                      _openDetails,
                      onConfirm:
                      _confirmBooking,
                      onReject:
                      _rejectBooking,
                      onComplete:
                      _completeBooking,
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

class _ProviderBookingList
    extends StatelessWidget {
  final List<BookingModel> bookings;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<BookingModel>
  onOpenDetails;
  final ValueChanged<BookingModel>
  onConfirm;
  final ValueChanged<BookingModel>
  onReject;
  final ValueChanged<BookingModel>
  onComplete;

  const _ProviderBookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onOpenDetails,
    required this.onConfirm,
    required this.onReject,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return _EmptyProviderBookings(
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return ListView.separated(
      padding:
      const EdgeInsets.fromLTRB(
        12,
        12,
        12,
        24,
      ),
      itemCount: bookings.length,
      separatorBuilder:
          (context, index) {
        return const SizedBox(
          height: 12,
        );
      },
      itemBuilder: (context, index) {
        final BookingModel booking =
        bookings[index];

        return _ProviderBookingCard(
          booking: booking,
          onTap: () {
            onOpenDetails(booking);
          },
          onConfirm:
          booking.status ==
              BookingStatus.pending
              ? () {
            onConfirm(booking);
          }
              : null,
          onReject:
          booking.status ==
              BookingStatus.pending
              ? () {
            onReject(booking);
          }
              : null,
          onComplete:
          booking.status ==
              BookingStatus.confirmed
              ? () {
            onComplete(booking);
          }
              : null,
        );
      },
    );
  }
}

class _ProviderBookingCard
    extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;
  final VoidCallback? onComplete;

  const _ProviderBookingCard({
    required this.booking,
    required this.onTap,
    this.onConfirm,
    this.onReject,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius:
      BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(16),
            border: Border.all(
              color:
              AppColors.borderColor,
            ),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius:
                    const BorderRadius.only(
                      topLeft:
                      Radius.circular(16),
                    ),
                    child: SizedBox(
                      width: 110,
                      height: 116,
                      child:
                      _ProviderBookingImage(
                        imageUrl: booking
                            .gearImageUrl,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                      const EdgeInsets.all(
                        12,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          Row(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Expanded(
                                child: Text(
                                  booking.gearName,
                                  maxLines: 2,
                                  overflow:
                                  TextOverflow
                                      .ellipsis,
                                  style:
                                  const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              _ProviderStatusBadge(
                                status:
                                booking.status,
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 7,
                          ),
                          Text(
                            booking.renterName
                                .trim()
                                .isEmpty
                                ? 'CampMate Renter'
                                : booking
                                .renterName,
                            maxLines: 1,
                            overflow:
                            TextOverflow
                                .ellipsis,
                            style:
                            const TextStyle(
                              color:
                              Colors.black54,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(
                            height: 7,
                          ),
                          Text(
                            '${_formatDate(booking.startDate)} - ${_formatDate(booking.endDate)}',
                            maxLines: 1,
                            overflow:
                            TextOverflow
                                .ellipsis,
                            style:
                            const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(
                            height: 7,
                          ),
                          Text(
                            'Rs. ${booking.totalPrice.toStringAsFixed(2)}',
                            style:
                            const TextStyle(
                              color: AppColors
                                  .campGreen,
                              fontWeight:
                              FontWeight
                                  .bold,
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
                padding:
                const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onTap,
                        icon: const Icon(
                          Icons
                              .visibility_outlined,
                          size: 18,
                        ),
                        label: const Text(
                          'Details',
                        ),
                      ),
                    ),
                    if (onConfirm != null) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child:
                        ElevatedButton.icon(
                          onPressed: onConfirm,
                          icon: const Icon(
                            Icons
                                .check_circle_outline,
                            size: 18,
                          ),
                          label: const Text(
                            'Accept',
                          ),
                        ),
                      ),
                    ],
                    if (onReject != null) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child:
                        OutlinedButton.icon(
                          onPressed: onReject,
                          icon: const Icon(
                            Icons
                                .cancel_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Reject',
                          ),
                          style:
                          OutlinedButton
                              .styleFrom(
                            foregroundColor:
                            Colors.red,
                            side:
                            const BorderSide(
                              color:
                              Colors.red,
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (onComplete != null) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child:
                        ElevatedButton.icon(
                          onPressed: onComplete,
                          icon: const Icon(
                            Icons
                                .task_alt_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Complete',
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

class _ProviderBookingImage
    extends StatelessWidget {
  final String imageUrl;

  const _ProviderBookingImage({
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
            size: 45,
            color:
            AppColors.campGreen,
          ),
        ),
      );
    }

    return Image.network(
      cleanUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy:
      WebHtmlElementStrategy.prefer,
      loadingBuilder: (
          context,
          child,
          progress,
          ) {
        if (progress == null) {
          return child;
        }

        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(
            child:
            CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        );
      },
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
              color:
              AppColors.campGreen,
            ),
          ),
        );
      },
    );
  }
}

class _ProviderStatusBadge
    extends StatelessWidget {
  final String status;

  const _ProviderStatusBadge({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;
    String label;

    switch (status) {
      case BookingStatus.confirmed:
        background =
        const Color(0xFFE2F3E7);
        foreground =
            AppColors.campGreen;
        label = 'Confirmed';
        break;
      case BookingStatus.completed:
        background =
        const Color(0xFFE3F2FD);
        foreground = Colors.blue;
        label = 'Completed';
        break;
      case BookingStatus.rejected:
        background =
        const Color(0xFFFFE5E5);
        foreground = Colors.red;
        label = 'Rejected';
        break;
      case BookingStatus.cancelled:
        background =
        const Color(0xFFFFE5E5);
        foreground = Colors.red;
        label = 'Cancelled';
        break;
      case BookingStatus.pending:
      default:
        background =
        const Color(0xFFFFF3CD);
        foreground =
            Colors.orange.shade800;
        label = 'Pending';
    }

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyProviderBookings
    extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyProviderBookings({
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons
                  .calendar_month_outlined,
              size: 85,
              color:
              AppColors.campGreen,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign:
              TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight:
                FontWeight.bold,
                color:
                AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign:
              TextAlign.center,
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

class _ProviderBookingError
    extends StatelessWidget {
  final String message;

  const _ProviderBookingError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: Colors.red,
            ),
            const SizedBox(height: 14),
            const Text(
              'Unable to load bookings',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign:
              TextAlign.center,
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
