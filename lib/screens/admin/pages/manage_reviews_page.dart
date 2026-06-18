import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

enum ReviewFilter {
  all,
  fiveStars,
  fourStars,
  threeOrBelow,
}

class ManageReviewsPage extends StatefulWidget {
  const ManageReviewsPage({super.key});

  @override
  State<ManageReviewsPage> createState() =>
      _ManageReviewsPageState();
}

class _ManageReviewsPageState extends State<ManageReviewsPage> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController =
      TextEditingController();

  ReviewFilter _selectedFilter = ReviewFilter.all;

  String _searchText = '';
  String? _deletingReviewId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.collectionStream('reviews'),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorView(
            message: snapshot.error.toString(),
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

        final List<Map<String, dynamic>> reviews =
            List<Map<String, dynamic>>.from(
          snapshot.data ?? [],
        );

        reviews.sort((first, second) {
          final DateTime? firstDate =
              _toDateTime(first['createdAt']);

          final DateTime? secondDate =
              _toDateTime(second['createdAt']);

          if (firstDate == null || secondDate == null) {
            return 0;
          }

          return secondDate.compareTo(firstDate);
        });

        final List<Map<String, dynamic>> filteredReviews =
            _filterReviews(reviews);

        final double averageRating =
            _calculateAverageRating(reviews);

        final int fiveStarCount = reviews.where((review) {
          return _rating(review) >= 4.5;
        }).length;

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
                          icon: Icons.reviews_outlined,
                          value: reviews.length.toString(),
                          label: 'Total',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          icon: Icons.star_outline,
                          value:
                              averageRating.toStringAsFixed(1),
                          label: 'Average',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryCard(
                          icon:
                              Icons.workspace_premium_outlined,
                          value: fiveStarCount.toString(),
                          label: '5 Stars',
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
                          'Search renter, gear or comment',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.campGreen,
                      ),
                      suffixIcon: _searchText.trim().isEmpty
                          ? const Icon(
                              Icons.tune_outlined,
                              color: Colors.black45,
                            )
                          : IconButton(
                              onPressed: _clearSearch,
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
                          filter: ReviewFilter.all,
                        ),
                        _filterChip(
                          label: '5 Stars',
                          filter: ReviewFilter.fiveStars,
                        ),
                        _filterChip(
                          label: '4 Stars',
                          filter: ReviewFilter.fourStars,
                        ),
                        _filterChip(
                          label: '3 or Below',
                          filter:
                              ReviewFilter.threeOrBelow,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${filteredReviews.length} '
                          '${filteredReviews.length == 1 ? 'review' : 'reviews'} found',
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (_selectedFilter !=
                              ReviewFilter.all ||
                          _searchText.trim().isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(
                            Icons.filter_alt_off_outlined,
                            size: 17,
                          ),
                          label: const Text('Clear'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: filteredReviews.isEmpty
                  ? _EmptyReviewView(
                      onClear: _clearFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        4,
                        14,
                        24,
                      ),
                      itemCount: filteredReviews.length,
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 10);
                      },
                      itemBuilder: (context, index) {
                        final Map<String, dynamic> review =
                            filteredReviews[index];

                        final String reviewId =
                            (review['id'] ?? '').toString();

                        return _ReviewCard(
                          review: review,
                          isDeleting:
                              _deletingReviewId == reviewId,
                          onViewDetails: () {
                            _showReviewDetails(review);
                          },
                          onDelete: () {
                            _confirmDelete(review);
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
    required ReviewFilter filter,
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
          color: selected
              ? Colors.white
              : Colors.black87,
          fontSize: 12,
          fontWeight: selected
              ? FontWeight.bold
              : FontWeight.normal,
        ),
        onSelected: (_) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  List<Map<String, dynamic>> _filterReviews(
    List<Map<String, dynamic>> reviews,
  ) {
    final String query =
        _searchText.trim().toLowerCase();

    return reviews.where((review) {
      final String renter =
          _renterName(review).toLowerCase();

      final String gear =
          _gearName(review).toLowerCase();

      final String comment =
          _comment(review).toLowerCase();

      final double rating = _rating(review);

      final bool searchMatches =
          query.isEmpty ||
              renter.contains(query) ||
              gear.contains(query) ||
              comment.contains(query);

      bool filterMatches;

      switch (_selectedFilter) {
        case ReviewFilter.fiveStars:
          filterMatches = rating >= 4.5;
          break;

        case ReviewFilter.fourStars:
          filterMatches =
              rating >= 3.5 && rating < 4.5;
          break;

        case ReviewFilter.threeOrBelow:
          filterMatches = rating < 3.5;
          break;

        case ReviewFilter.all:
          filterMatches = true;
          break;
      }

      return searchMatches && filterMatches;
    }).toList();
  }

  double _calculateAverageRating(
    List<Map<String, dynamic>> reviews,
  ) {
    if (reviews.isEmpty) {
      return 0;
    }

    double total = 0;

    for (final Map<String, dynamic> review in reviews) {
      total += _rating(review);
    }

    return total / reviews.length;
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchText = '';
    });
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchText = '';
      _selectedFilter = ReviewFilter.all;
    });
  }

  Future<void> _confirmDelete(
    Map<String, dynamic> review,
  ) async {
    final String reviewId =
        (review['id'] ?? '').toString();

    if (reviewId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review ID is missing.'),
        ),
      );

      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Delete Review?',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Do you want to delete the review from '
            '${_renterName(review)}?\n\n'
            'This action cannot be undone.',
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
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(
                Icons.delete_outline,
              ),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _deletingReviewId = reviewId;
    });

    try {
      await _adminService.deleteReview(reviewId);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.darkGreen,
          content: Text(
            'Review deleted successfully.',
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
            'Unable to delete review: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingReviewId = null;
        });
      }
    }
  }

  void _showReviewDetails(
    Map<String, dynamic> review,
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
                    _ReviewerAvatar(
                      review: review,
                      size: 60,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            _renterName(review),
                            style: const TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          _StarRating(
                            rating: _rating(review),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                _DetailRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'Gear',
                  value: _gearName(review),
                ),

                if (_providerName(review).isNotEmpty)
                  _DetailRow(
                    icon: Icons.storefront_outlined,
                    label: 'Provider',
                    value: _providerName(review),
                  ),

                _DetailRow(
                  icon: Icons.star_outline,
                  label: 'Rating',
                  value:
                      '${_rating(review).toStringAsFixed(1)} / 5',
                ),

                _DetailRow(
                  icon: Icons.schedule_outlined,
                  label: 'Submitted',
                  value: _dateText(
                    review['createdAt'],
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Comment',
                  style: TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAF7),
                    borderRadius:
                        BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.borderColor,
                    ),
                  ),
                  child: Text(
                    _comment(review).isEmpty
                        ? 'No comment provided.'
                        : _comment(review),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);

                      _confirmDelete(review);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(
                        color: Colors.red,
                      ),
                      minimumSize:
                          const Size.fromHeight(48),
                    ),
                    icon: const Icon(
                      Icons.delete_outline,
                    ),
                    label: const Text(
                      'Delete Review',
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
  final String value;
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
            value,
            style: const TextStyle(
              color: AppColors.campGreen,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  final bool isDeleting;
  final VoidCallback onViewDetails;
  final VoidCallback onDelete;

  const _ReviewCard({
    required this.review,
    required this.isDeleting,
    required this.onViewDetails,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final String comment = _comment(review);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewDetails,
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
              _ReviewerAvatar(
                review: review,
                size: 48,
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      _renterName(review),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      _gearName(review),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(height: 7),

                    _StarRating(
                      rating: _rating(review),
                      size: 18,
                    ),

                    const SizedBox(height: 7),

                    Text(
                      comment.isEmpty
                          ? 'No comment provided.'
                          : comment,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      _dateText(review['createdAt']),
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              if (isDeleting)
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
                      onViewDetails();
                    }

                    if (value == 'delete') {
                      onDelete();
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
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Delete Review',
                              style: TextStyle(
                                color: Colors.red,
                              ),
                            ),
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

class _StarRating extends StatelessWidget {
  final double rating;
  final double size;

  const _StarRating({
    required this.rating,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(5, (index) {
          return Icon(
            index < rating.round()
                ? Icons.star
                : Icons.star_border,
            color: Colors.amber,
            size: size,
          );
        }),
        const SizedBox(width: 6),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ReviewerAvatar extends StatelessWidget {
  final Map<String, dynamic> review;
  final double size;

  const _ReviewerAvatar({
    required this.review,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final String name = _renterName(review);

    final String initial = name.trim().isEmpty
        ? 'R'
        : name.trim().substring(0, 1).toUpperCase();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFDCEFE2),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFB8DCC4),
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: AppColors.campGreen,
            fontWeight: FontWeight.bold,
            fontSize: size * 0.34,
          ),
        ),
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

class _EmptyReviewView extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyReviewView({
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.rate_review_outlined,
              size: 72,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 14),
            const Text(
              'No reviews found',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try changing the search text or filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(
                Icons.filter_alt_off_outlined,
              ),
              label: const Text(
                'Clear Filters',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Unable to load reviews.\n\n$message',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

double _rating(
  Map<String, dynamic> review,
) {
  final dynamic value = review['rating'];

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(
        value?.toString() ?? '',
      ) ??
      0;
}

String _renterName(
  Map<String, dynamic> review,
) {
  final String value =
      (review['renterName'] ??
              review['reviewerName'] ??
              'CampMate Renter')
          .toString()
          .trim();

  return value.isEmpty
      ? 'CampMate Renter'
      : value;
}

String _gearName(
  Map<String, dynamic> review,
) {
  final String value =
      (review['gearName'] ??
              review['itemName'] ??
              'Gear item')
          .toString()
          .trim();

  return value.isEmpty
      ? 'Gear item'
      : value;
}

String _providerName(
  Map<String, dynamic> review,
) {
  return (review['providerName'] ?? '')
      .toString()
      .trim();
}

String _comment(
  Map<String, dynamic> review,
) {
  return (review['comment'] ?? '')
      .toString()
      .trim();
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
    return 'Date not available';
  }

  final String day =
      date.day.toString().padLeft(2, '0');

  final String month =
      date.month.toString().padLeft(2, '0');

  return '$day/$month/${date.year}';
}