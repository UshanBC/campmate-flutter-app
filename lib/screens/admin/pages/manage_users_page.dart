import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

enum UserFilter {
  all,
  active,
  suspended,
  renters,
  providers,
  admins,
}

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() =>
      _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController =
      TextEditingController();

  UserFilter _selectedFilter = UserFilter.all;

  String _searchText = '';
  String? _updatingUserId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.getAllUsers(),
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

        final List<Map<String, dynamic>> allUsers =
            snapshot.data ?? [];

        final List<Map<String, dynamic>> visibleUsers =
            _filterUsers(allUsers);

        final int suspendedCount = allUsers
            .where(
              (user) => user['isSuspended'] == true,
            )
            .length;

        final int activeCount =
            allUsers.length - suspendedCount;

        return Column(
          children: [
            Container(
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
                  _SummarySection(
                    totalUsers: allUsers.length,
                    activeUsers: activeCount,
                    suspendedUsers: suspendedCount,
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
                          'Search name, email or role',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.campGreen,
                      ),
                      suffixIcon:
                          _searchText.trim().isEmpty
                              ? const Icon(
                                  Icons
                                      .manage_search_outlined,
                                  color:
                                      Colors.black45,
                                )
                              : IconButton(
                                  tooltip:
                                      'Clear search',
                                  onPressed:
                                      _clearSearch,
                                  icon: const Icon(
                                    Icons.close,
                                  ),
                                ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      enabledBorder:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                        borderSide:
                            const BorderSide(
                          color:
                              AppColors.borderColor,
                        ),
                      ),
                      focusedBorder:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                        borderSide:
                            const BorderSide(
                          color:
                              AppColors.campGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection:
                          Axis.horizontal,
                      children: [
                        _filterChip(
                          label: 'All',
                          filter: UserFilter.all,
                        ),
                        _filterChip(
                          label: 'Active',
                          filter:
                              UserFilter.active,
                        ),
                        _filterChip(
                          label: 'Suspended',
                          filter:
                              UserFilter.suspended,
                        ),
                        _filterChip(
                          label: 'Renters',
                          filter:
                              UserFilter.renters,
                        ),
                        _filterChip(
                          label: 'Providers',
                          filter:
                              UserFilter.providers,
                        ),
                        _filterChip(
                          label: 'Admins',
                          filter:
                              UserFilter.admins,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${visibleUsers.length} '
                          '${visibleUsers.length == 1 ? 'user' : 'users'} found',
                          style: const TextStyle(
                            color:
                                AppColors.darkGreen,
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (_selectedFilter !=
                              UserFilter.all ||
                          _searchText
                              .trim()
                              .isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          style:
                              TextButton.styleFrom(
                            foregroundColor:
                                AppColors.campGreen,
                          ),
                          icon: const Icon(
                            Icons
                                .filter_alt_off_outlined,
                            size: 17,
                          ),
                          label:
                              const Text('Clear'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: visibleUsers.isEmpty
                  ? _EmptyUsersView(
                      onClear: _clearFilters,
                    )
                  : RefreshIndicator(
                      color:
                          AppColors.campGreen,
                      onRefresh: () async {
                        setState(() {});
                      },
                      child:
                          ListView.separated(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        padding:
                            const EdgeInsets.fromLTRB(
                          14,
                          4,
                          14,
                          24,
                        ),
                        itemCount:
                            visibleUsers.length,
                        separatorBuilder:
                            (context, index) {
                          return const SizedBox(
                            height: 10,
                          );
                        },
                        itemBuilder:
                            (context, index) {
                          final Map<String,
                                  dynamic> user =
                              visibleUsers[index];

                          final String userId =
                              user['id']
                                  .toString();

                          return _UserCard(
                            user: user,
                            isCurrentAdmin:
                                userId ==
                                    _adminService
                                        .currentUid,
                            isUpdating:
                                _updatingUserId ==
                                    userId,
                            onViewDetails: () {
                              _showUserDetails(
                                user,
                              );
                            },
                            onChangeStatus: () {
                              _confirmStatusChange(
                                user,
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _filterChip({
    required String label,
    required UserFilter filter,
  }) {
    final bool selected =
        _selectedFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor:
            AppColors.campGreen,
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
              : FontWeight.w500,
        ),
        onSelected: (_) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  List<Map<String, dynamic>> _filterUsers(
    List<Map<String, dynamic>> users,
  ) {
    final String query =
        _searchText.trim().toLowerCase();

    return users.where((user) {
      final String name =
          _displayName(user).toLowerCase();

      final String email =
          (user['email'] ?? '')
              .toString()
              .toLowerCase();

      final List<String> roles =
          _getRoles(user);

      final bool suspended =
          user['isSuspended'] == true;

      final bool matchesSearch =
          query.isEmpty ||
              name.contains(query) ||
              email.contains(query) ||
              roles.any(
                (role) =>
                    role.contains(query),
              );

      bool matchesFilter;

      switch (_selectedFilter) {
        case UserFilter.active:
          matchesFilter = !suspended;
          break;

        case UserFilter.suspended:
          matchesFilter = suspended;
          break;

        case UserFilter.renters:
          matchesFilter =
              roles.contains('renter');
          break;

        case UserFilter.providers:
          matchesFilter =
              roles.contains('provider');
          break;

        case UserFilter.admins:
          matchesFilter =
              roles.contains('superadmin');
          break;

        case UserFilter.all:
          matchesFilter = true;
          break;
      }

      return matchesSearch &&
          matchesFilter;
    }).toList();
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
      _selectedFilter =
          UserFilter.all;
    });
  }

  Future<void> _confirmStatusChange(
    Map<String, dynamic> user,
  ) async {
    final String userId =
        user['id'].toString();

    final String name =
        _displayName(user);

    final bool currentlySuspended =
        user['isSuspended'] == true;

    if (userId ==
            _adminService.currentUid &&
        !currentlySuspended) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'You cannot suspend your own administrator account.',
          ),
        ),
      );

      return;
    }

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            currentlySuspended
                ? 'Reactivate user?'
                : 'Suspend user?',
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            currentlySuspended
                ? '$name will be able to access CampMate again.'
                : '$name will not be able to use CampMate until an administrator reactivates the account.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              style:
                  TextButton.styleFrom(
                foregroundColor:
                    Colors.black54,
              ),
              child:
                  const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    currentlySuspended
                        ? AppColors.campGreen
                        : Colors.red,
                foregroundColor:
                    Colors.white,
              ),
              icon: Icon(
                currentlySuspended
                    ? Icons
                        .check_circle_outline
                    : Icons.block_outlined,
              ),
              label: Text(
                currentlySuspended
                    ? 'Reactivate'
                    : 'Suspend',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _updatingUserId = userId;
    });

    try {
      await _adminService
          .setUserSuspended(
        userId,
        !currentlySuspended,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor:
              AppColors.darkGreen,
          content: Text(
            currentlySuspended
                ? '$name has been reactivated.'
                : '$name has been suspended.',
          ),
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
                ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingUserId = null;
        });
      }
    }
  }

  void _showUserDetails(
    Map<String, dynamic> user,
  ) {
    final bool suspended =
        user['isSuspended'] == true;

    final List<String> roles =
        _getRoles(user);

    final String phone =
        (user['phone'] ?? '')
            .toString()
            .trim();

    final String address =
        (user['address'] ?? '')
            .toString()
            .trim();

    final String businessName =
        (user['businessName'] ?? '')
            .toString()
            .trim();

    final String businessLocation =
        (user['businessLocation'] ?? '')
            .toString()
            .trim();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding:
                EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 +
                  MediaQuery.of(
                    sheetContext,
                  ).viewInsets.bottom,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.black12,
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    _UserAvatar(
                      user: user,
                      size: 68,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            _displayName(
                              user,
                            ),
                            style:
                                const TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              color: AppColors
                                  .darkGreen,
                            ),
                          ),
                          const SizedBox(
                            height: 3,
                          ),
                          Text(
                            (user['email'] ??
                                    'No email')
                                .toString(),
                            style:
                                const TextStyle(
                              color:
                                  Colors.black54,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          _StatusBadge(
                            suspended:
                                suspended,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  'Account roles',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    color:
                        AppColors.darkGreen,
                  ),
                ),

                const SizedBox(height: 9),

                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: roles.isEmpty
                      ? const [
                          _RoleBadge(
                            role: 'No role',
                          ),
                        ]
                      : roles
                          .map(
                            (role) =>
                                _RoleBadge(
                              role: role,
                            ),
                          )
                          .toList(),
                ),

                const SizedBox(height: 20),

                _DetailRow(
                  icon:
                      Icons.phone_outlined,
                  label: 'Phone',
                  value: phone.isEmpty
                      ? 'Not provided'
                      : phone,
                ),

                _DetailRow(
                  icon: Icons
                      .location_on_outlined,
                  label: 'Address',
                  value: address.isEmpty
                      ? 'Not provided'
                      : address,
                ),

                if (businessName.isNotEmpty)
                  _DetailRow(
                    icon: Icons
                        .storefront_outlined,
                    label: 'Business',
                    value: businessName,
                  ),

                if (businessLocation
                    .isNotEmpty)
                  _DetailRow(
                    icon:
                        Icons.map_outlined,
                    label:
                        'Business location',
                    value:
                        businessLocation,
                  ),

                _DetailRow(
                  icon:
                      Icons.schedule_outlined,
                  label: 'Status updated',
                  value: _timestampText(
                    user[
                        'statusUpdatedAt'],
                  ),
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  child: suspended
                      ? ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(
                              sheetContext,
                            );

                            _confirmStatusChange(
                              user,
                            );
                          },
                          style:
                              ElevatedButton
                                  .styleFrom(
                            backgroundColor:
                                AppColors
                                    .campGreen,
                            foregroundColor:
                                Colors.white,
                            minimumSize:
                                const Size
                                    .fromHeight(
                              48,
                            ),
                          ),
                          icon: const Icon(
                            Icons
                                .check_circle_outline,
                          ),
                          label: const Text(
                            'Reactivate User',
                          ),
                        )
                      : OutlinedButton.icon(
                          onPressed:
                              user['id']
                                          .toString() ==
                                      _adminService
                                          .currentUid
                                  ? null
                                  : () {
                                      Navigator.pop(
                                        sheetContext,
                                      );

                                      _confirmStatusChange(
                                        user,
                                      );
                                    },
                          style:
                              OutlinedButton
                                  .styleFrom(
                            foregroundColor:
                                Colors.red,
                            minimumSize:
                                const Size
                                    .fromHeight(
                              48,
                            ),
                            side:
                                const BorderSide(
                              color: Colors.red,
                            ),
                          ),
                          icon: const Icon(
                            Icons.block_outlined,
                          ),
                          label: const Text(
                            'Suspend User',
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

  static String _displayName(
    Map<String, dynamic> user,
  ) {
    final String name =
        (user['fullName'] ??
                user['name'] ??
                '')
            .toString()
            .trim();

    if (name.isNotEmpty) {
      return name;
    }

    final String email =
        (user['email'] ?? '')
            .toString()
            .trim();

    if (email.isNotEmpty) {
      return email;
    }

    return 'Unnamed user';
  }

  static List<String> _getRoles(
    Map<String, dynamic> user,
  ) {
    final dynamic rolesData =
        user['roles'];

    if (rolesData is! List) {
      return <String>[];
    }

    return rolesData
        .map(
          (role) =>
              role.toString().toLowerCase(),
        )
        .toSet()
        .toList();
  }

  static String _timestampText(
    dynamic value,
  ) {
    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) {
      return 'Not available';
    }

    final String day =
        date.day.toString().padLeft(2, '0');

    final String month =
        date.month.toString().padLeft(2, '0');

    final String hour =
        date.hour.toString().padLeft(2, '0');

    final String minute =
        date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} $hour:$minute';
  }
}

class _SummarySection extends StatelessWidget {
  final int totalUsers;
  final int activeUsers;
  final int suspendedUsers;

  const _SummarySection({
    required this.totalUsers,
    required this.activeUsers,
    required this.suspendedUsers,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.people_outline,
            value: totalUsers,
            label: 'Total',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon:
                Icons.verified_user_outlined,
            value: activeUsers,
            label: 'Active',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.block_outlined,
            value: suspendedUsers,
            label: 'Suspended',
            isWarning:
                suspendedUsers > 0,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final bool isWarning;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isWarning
        ? Colors.red
        : AppColors.campGreen;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 21,
          ),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow:
                TextOverflow.ellipsis,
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

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final bool isCurrentAdmin;
  final bool isUpdating;
  final VoidCallback onViewDetails;
  final VoidCallback onChangeStatus;

  const _UserCard({
    required this.user,
    required this.isCurrentAdmin,
    required this.isUpdating,
    required this.onViewDetails,
    required this.onChangeStatus,
  });

  @override
  Widget build(BuildContext context) {
    final bool suspended =
        user['isSuspended'] == true;

    final List<String> roles =
        _roles(user);

    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewDetails,
        child: Container(
          padding:
              const EdgeInsets.fromLTRB(
            12,
            12,
            5,
            12,
          ),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(
              15,
            ),
            border: Border.all(
              color: suspended
                  ? const Color(
                      0xFFFFC7C7,
                    )
                  : AppColors
                      .borderColor,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _UserAvatar(
                user: user,
                size: 48,
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _name(user),
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              color: AppColors
                                  .darkGreen,
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 5,
                        ),
                        _StatusBadge(
                          suspended:
                              suspended,
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    Text(
                      (user['email'] ??
                              'No email')
                          .toString(),
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 12,
                        color:
                            Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: [
                        if (roles.isEmpty)
                          const _RoleBadge(
                            role: 'No role',
                          )
                        else
                          ...roles.map(
                            (role) =>
                                _RoleBadge(
                              role: role,
                            ),
                          ),
                        if (isCurrentAdmin)
                          const _RoleBadge(
                            role: 'You',
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 3),

              if (isUpdating)
                const Padding(
                  padding:
                      EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors
                          .campGreen,
                    ),
                  ),
                )
              else
                PopupMenuButton<String>(
                  tooltip: 'User actions',
                  color: Colors.white,
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.black54,
                  ),
                  onSelected: (value) {
                    if (value ==
                        'details') {
                      onViewDetails();
                    }

                    if (value ==
                        'status') {
                      onChangeStatus();
                    }
                  },
                  itemBuilder: (context) {
                    return [
                      const PopupMenuItem<
                          String>(
                        value: 'details',
                        child: Row(
                          children: [
                            Icon(
                              Icons
                                  .person_search_outlined,
                              color: AppColors
                                  .campGreen,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'View details',
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'status',
                        enabled:
                            !(isCurrentAdmin &&
                                !suspended),
                        child: Row(
                          children: [
                            Icon(
                              suspended
                                  ? Icons
                                      .check_circle_outline
                                  : Icons
                                      .block_outlined,
                              color: suspended
                                  ? AppColors
                                      .campGreen
                                  : Colors.red,
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Text(
                              suspended
                                  ? 'Reactivate user'
                                  : 'Suspend user',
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

  static String _name(
    Map<String, dynamic> user,
  ) {
    final String name =
        (user['fullName'] ??
                user['name'] ??
                '')
            .toString()
            .trim();

    if (name.isNotEmpty) {
      return name;
    }

    return (user['email'] ??
            'Unnamed user')
        .toString();
  }

  static List<String> _roles(
    Map<String, dynamic> user,
  ) {
    final dynamic value =
        user['roles'];

    if (value is! List) {
      return <String>[];
    }

    return value
        .map(
          (item) =>
              item.toString().toLowerCase(),
        )
        .toList();
  }
}

class _UserAvatar extends StatelessWidget {
  final Map<String, dynamic> user;
  final double size;

  const _UserAvatar({
    required this.user,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final String imageUrl =
        (user['profileImageUrl'] ?? '')
            .toString()
            .trim();

    final String initial =
        _getInitial(user);

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color:
            const Color(0xFFDCEFE2),
        shape: BoxShape.circle,
        border: Border.all(
          color:
              const Color(0xFFB8DCC4),
        ),
      ),
      child: imageUrl.isEmpty
          ? Center(
              child: Text(
                initial,
                style: TextStyle(
                  color:
                      AppColors.campGreen,
                  fontWeight:
                      FontWeight.bold,
                  fontSize: size * 0.35,
                ),
              ),
            )
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              webHtmlElementStrategy:
                  WebHtmlElementStrategy
                      .prefer,
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: AppColors
                          .campGreen,
                      fontWeight:
                          FontWeight.bold,
                      fontSize:
                          size * 0.35,
                    ),
                  ),
                );
              },
            ),
    );
  }

  static String _getInitial(
    Map<String, dynamic> user,
  ) {
    final String value =
        (user['fullName'] ??
                user['name'] ??
                user['email'] ??
                'U')
            .toString()
            .trim();

    if (value.isEmpty) {
      return 'U';
    }

    return value
        .substring(0, 1)
        .toUpperCase();
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;

  const _RoleBadge({
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    String label = role;

    if (role.toLowerCase() ==
        'superadmin') {
      label = 'Admin';
    } else if (role.toLowerCase() ==
        'provider') {
      label = 'Provider';
    } else if (role.toLowerCase() ==
        'renter') {
      label = 'Renter';
    } else if (role.toLowerCase() ==
        'you') {
      label = 'You';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color:
            const Color(0xFFDCEFE2),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.campGreen,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool suspended;

  const _StatusBadge({
    required this.suspended,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = suspended
        ? Colors.red
        : AppColors.campGreen;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Text(
        suspended
            ? 'Suspended'
            : 'Active',
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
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
      margin:
          const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color:
            const Color(0xFFF7FAF7),
        borderRadius:
            BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color:
                AppColors.campGreen,
            size: 21,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      const TextStyle(
                    fontSize: 11,
                    color:
                        Colors.black54,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style:
                      const TextStyle(
                    fontSize: 13,
                    color: AppColors
                        .darkGreen,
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

class _EmptyUsersView
    extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyUsersView({
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons
                  .person_search_outlined,
              size: 72,
              color:
                  AppColors.campGreen,
            ),
            const SizedBox(height: 14),
            const Text(
              'No users found',
              style: TextStyle(
                fontSize: 19,
                fontWeight:
                    FontWeight.bold,
                color:
                    AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try changing the search text or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(
                Icons
                    .filter_alt_off_outlined,
              ),
              label:
                  const Text('Clear Filters'),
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
        padding:
            const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 65,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load users',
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