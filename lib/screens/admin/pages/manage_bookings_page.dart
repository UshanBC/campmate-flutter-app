import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

enum BookingFilter {
  all,
  pending,
  confirmed,
  completed,
  cancelled,
  rejected,
}

class ManageBookingsPage extends StatefulWidget {
  const ManageBookingsPage({super.key});

  @override
  State<ManageBookingsPage> createState() =>
      _ManageBookingsPageState();
}

class _ManageBookingsPageState
    extends State<ManageBookingsPage> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController =
      TextEditingController();

  BookingFilter _selectedFilter = BookingFilter.all;

  String _searchText = '';
  String? _updatingBookingId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.getAllBookings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Unable to load bookings.\n\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.campGreen,
            ),
          );
        }

        final List<Map<String, dynamic>> allBookings =
            snapshot.data ?? [];

        final List<Map<String, dynamic>> filteredBookings =
            _filterBookings(allBookings);

        final int activeCount = allBookings.where((booking) {
          final String status = _status(booking);

          return status == 'pending' ||
              status == 'confirmed';
        }).length;

        final int completedCount = allBookings
            .where(
              (booking) =>
                  _status(booking) == 'completed',
            )
            .length;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.lightBg,
              padding: const EdgeInsets.fromLTRB(
                14,
                14,
                14,
                10,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.book_outlined,
                          value: allBookings.length,
                          label: 'Total',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          icon:
                              Icons.pending_actions_outlined,
                          value: activeCount,
                          label: 'Active',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.task_alt_outlined,
                          value: completedCount,
                          label: 'Completed',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Search gear, renter or provider',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.campGreen,
                      ),
                      suffixIcon:
                          _searchText.trim().isEmpty
                              ? const Icon(
                                  Icons.tune_outlined,
                                  color: Colors.black45,
                                )
                              : IconButton(
                                  onPressed: () {
                                    _searchController.clear();

                                    setState(() {
                                      _searchText = '';
                                    });
                                  },
                                  icon: const Icon(
                                    Icons.close,
                                  ),
                                ),
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.borderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.campGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip(
                          label: 'All',
                          filter: BookingFilter.all,
                        ),
                        _filterChip(
                          label: 'Pending',
                          filter: BookingFilter.pending,
                        ),
                        _filterChip(
                          label: 'Confirmed',
                          filter: BookingFilter.confirmed,
                        ),
                        _filterChip(
                          label: 'Completed',
                          filter: BookingFilter.completed,
                        ),
                        _filterChip(
                          label: 'Cancelled',
                          filter: BookingFilter.cancelled,
                        ),
                        _filterChip(
                          label: 'Rejected',
                          filter: BookingFilter.rejected,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '${filteredBookings.length} '
                    '${filteredBookings.length == 1 ? 'booking' : 'bookings'} found',
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: filteredBookings.isEmpty
                  ? const Center(
                      child: Text(
                        'No bookings found.',
                        style: TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        5,
                        14,
                        24,
                      ),
                      itemCount: filteredBookings.length,
                      separatorBuilder:
                          (context, index) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        final Map<String, dynamic> booking =
                            filteredBookings[index];

                        final String bookingId =
                            (booking['id'] ?? '').toString();

                        return _BookingCard(
                          booking: booking,
                          isUpdating:
                              _updatingBookingId == bookingId,
                          onView: () {
                            _showBookingDetails(booking);
                          },
                          onChangeStatus: () {
                            _changeBookingStatus(booking);
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip({
    required String label,
    required BookingFilter filter,
  }) {
    final bool selected = _selectedFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.campGreen,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected
              ? AppColors.campGreen
              : AppColors.borderColor,
        ),
        labelStyle: TextStyle(
          color:
              selected ? Colors.white : Colors.black87,
          fontWeight:
              selected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (_) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  List<Map<String, dynamic>> _filterBookings(
    List<Map<String, dynamic>> bookings,
  ) {
    final String query =
        _searchText.trim().toLowerCase();

    return bookings.where((booking) {
      final String gear =
          _gearName(booking).toLowerCase();

      final String renter =
          _renterName(booking).toLowerCase();

      final String provider =
          _providerName(booking).toLowerCase();

      final String status = _status(booking);

      final bool searchMatches =
          query.isEmpty ||
              gear.contains(query) ||
              renter.contains(query) ||
              provider.contains(query) ||
              status.contains(query);

      bool filterMatches = true;

      switch (_selectedFilter) {
        case BookingFilter.pending:
          filterMatches = status == 'pending';
          break;

        case BookingFilter.confirmed:
          filterMatches = status == 'confirmed';
          break;

        case BookingFilter.completed:
          filterMatches = status == 'completed';
          break;

        case BookingFilter.cancelled:
          filterMatches = status == 'cancelled';
          break;

        case BookingFilter.rejected:
          filterMatches = status == 'rejected';
          break;

        case BookingFilter.all:
          filterMatches = true;
          break;
      }

      return searchMatches && filterMatches;
    }).toList();
  }

  Future<void> _changeBookingStatus(
    Map<String, dynamic> booking,
  ) async {
    final String bookingId =
        (booking['id'] ?? '').toString();

    if (bookingId.isEmpty) {
      return;
    }

    final String currentStatus = _status(booking);

    final String? newStatus =
        await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Change Booking Status',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          children: [
            _StatusDialogOption(
              label: 'Pending',
              icon: Icons.schedule_outlined,
              selected: currentStatus == 'pending',
              onTap: () {
                Navigator.pop(dialogContext, 'pending');
              },
            ),
            _StatusDialogOption(
              label: 'Confirmed',
              icon: Icons.check_circle_outline,
              selected: currentStatus == 'confirmed',
              onTap: () {
                Navigator.pop(dialogContext, 'confirmed');
              },
            ),
            _StatusDialogOption(
              label: 'Completed',
              icon: Icons.task_alt_outlined,
              selected: currentStatus == 'completed',
              onTap: () {
                Navigator.pop(dialogContext, 'completed');
              },
            ),
            _StatusDialogOption(
              label: 'Cancelled',
              icon: Icons.cancel_outlined,
              selected: currentStatus == 'cancelled',
              warning: true,
              onTap: () {
                Navigator.pop(dialogContext, 'cancelled');
              },
            ),
            _StatusDialogOption(
              label: 'Rejected',
              icon: Icons.block_outlined,
              selected: currentStatus == 'rejected',
              warning: true,
              onTap: () {
                Navigator.pop(dialogContext, 'rejected');
              },
            ),
          ],
        );
      },
    );

    if (newStatus == null ||
        newStatus == currentStatus) {
      return;
    }

    setState(() {
      _updatingBookingId = bookingId;
    });

    try {
      await _adminService.updateBookingStatus(
        bookingId,
        newStatus,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.darkGreen,
          content: Text(
            'Booking status changed to '
            '${_capitalize(newStatus)}.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update booking: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingBookingId = null;
        });
      }
    }
  }

  void _showBookingDetails(
    Map<String, dynamic> booking,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              24,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCEFE2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: AppColors.campGreen,
                        size: 28,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            _gearName(booking),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 6),
                          _StatusBadge(
                            status: _status(booking),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                _DetailRow(
                  icon: Icons.person_outline,
                  label: 'Renter',
                  value: _renterName(booking),
                ),

                _DetailRow(
                  icon: Icons.storefront_outlined,
                  label: 'Provider',
                  value: _providerName(booking),
                ),

                _DetailRow(
                  icon: Icons.event_outlined,
                  label: 'Start Date',
                  value: _dateText(
                    booking['startDate'],
                  ),
                ),

                _DetailRow(
                  icon:
                      Icons.event_available_outlined,
                  label: 'End Date',
                  value: _dateText(
                    booking['endDate'],
                  ),
                ),

                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'Total Price',
                  value:
                      'Rs. ${_money(_totalPrice(booking))}',
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);

                      _changeBookingStatus(booking);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          AppColors.campGreen,
                      foregroundColor: Colors.white,
                      minimumSize:
                          const Size.fromHeight(48),
                    ),
                    icon: const Icon(
                      Icons
                          .published_with_changes_outlined,
                    ),
                    label: const Text(
                      'Change Status',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: AppColors.campGreen,
            size: 21,
          ),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.campGreen,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final bool isUpdating;
  final VoidCallback onView;
  final VoidCallback onChangeStatus;

  const _BookingCard({
    required this.booking,
    required this.isUpdating,
    required this.onView,
    required this.onChangeStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onView,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            12,
            12,
            5,
            12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.borderColor,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFFDCEFE2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.campGreen,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _gearName(booking),
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  AppColors.darkGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StatusBadge(
                          status: _status(booking),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Renter: ${_renterName(booking)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'Provider: ${_providerName(booking)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.date_range_outlined,
                          size: 14,
                          color: AppColors.campGreen,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${_dateText(booking['startDate'])} - '
                            '${_dateText(booking['endDate'])}',
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'Rs. ${_money(_totalPrice(booking))}',
                      style: const TextStyle(
                        color: AppColors.campGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              if (isUpdating)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.campGreen,
                    ),
                  ),
                )
              else
                PopupMenuButton<String>(
                  color: Colors.white,
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.black54,
                  ),
                  onSelected: (value) {
                    if (value == 'view') {
                      onView();
                    }

                    if (value == 'status') {
                      onChangeStatus();
                    }
                  },
                  itemBuilder: (context) {
                    return const [
                      PopupMenuItem<String>(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(
                              Icons.visibility_outlined,
                              color: AppColors.campGreen,
                            ),
                            SizedBox(width: 10),
                            Text('View Details'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'status',
                        child: Row(
                          children: [
                            Icon(
                              Icons
                                  .published_with_changes_outlined,
                              color: AppColors.campGreen,
                            ),
                            SizedBox(width: 10),
                            Text('Change Status'),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color color;

    switch (status) {
      case 'confirmed':
      case 'completed':
        color = AppColors.campGreen;
        break;

      case 'cancelled':
      case 'rejected':
        color = Colors.red;
        break;

      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(status),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StatusDialogOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool warning;
  final VoidCallback onTap;

  const _StatusDialogOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.warning = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color =
        warning ? Colors.red : AppColors.campGreen;

    return SimpleDialogOption(
      onPressed: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label),
          ),
          if (selected)
            const Icon(
              Icons.check,
              color: AppColors.campGreen,
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.campGreen,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _gearName(
  Map<String, dynamic> booking,
) {
  return (booking['gearName'] ??
          booking['itemName'] ??
          'Unknown gear')
      .toString();
}

String _renterName(
  Map<String, dynamic> booking,
) {
  return (booking['renterName'] ??
          booking['customerName'] ??
          'Unknown renter')
      .toString();
}

String _providerName(
  Map<String, dynamic> booking,
) {
  return (booking['providerName'] ??
          booking['ownerName'] ??
          'Unknown provider')
      .toString();
}

String _status(
  Map<String, dynamic> booking,
) {
  return (booking['status'] ?? 'pending')
      .toString()
      .trim()
      .toLowerCase();
}

dynamic _totalPrice(
  Map<String, dynamic> booking,
) {
  return booking['totalPrice'] ??
      booking['totalAmount'] ??
      booking['price'] ??
      0;
}

String _money(dynamic value) {
  if (value is num) {
    return value.toDouble().toStringAsFixed(2);
  }

  return double.tryParse(value?.toString() ?? '')
          ?.toStringAsFixed(2) ??
      '0.00';
}

DateTime? _toDateTime(dynamic value) {
  if (value is Timestamp) {
    return value.toDate();
  }

  if (value is DateTime) {
    return value;
  }

  if (value is String) {
    return DateTime.tryParse(value);
  }

  return null;
}

String _dateText(dynamic value) {
  final DateTime? date = _toDateTime(value);

  if (date == null) {
    return 'Not available';
  }

  final String day =
      date.day.toString().padLeft(2, '0');

  final String month =
      date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}

String _capitalize(String value) {
  if (value.isEmpty) {
    return '';
  }

  return value[0].toUpperCase() +
      value.substring(1);
}