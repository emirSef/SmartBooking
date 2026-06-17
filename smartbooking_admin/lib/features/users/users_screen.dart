import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_list_table.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/desktop_filter_popover.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/status_views.dart';
import '../technicians/widgets/technicians_tab.dart';
import 'models/user_models.dart';
import 'providers/users_provider.dart';
import 'widgets/user_form_dialog.dart';

class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  String? _roleFilter;
  bool? _activeFilter;
  Timer? _debounce;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController.addListener(_onSearchChanged);
    Future.microtask(() => ref.read(usersProvider.notifier).load(resetPage: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // refresh clear-icon visibility
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applyFilters);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF047857),
      ),
    );
  }

  void _applyFilters() {
    ref.read(usersProvider.notifier).applyFilters(
          UsersQuery(
            search: _searchController.text,
            role: _roleFilter,
            isActive: _activeFilter,
            page: 1,
          ),
        );
  }

  void _resetFilters() {
    _debounce?.cancel();
    setState(() {
      _searchController.clear();
      _roleFilter = null;
      _activeFilter = null;
    });
    _applyFilters();
  }

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _roleFilter != null ||
      _activeFilter != null;

  @override
  Widget build(BuildContext context) {
    ref.listen<UsersState>(usersProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        _showSnackBar(next.successMessage!, isError: false);
        ref.read(usersProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        _showSnackBar(next.errorMessage!, isError: true);
        ref.read(usersProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(usersProvider);
    final notifier = ref.read(usersProvider.notifier);
    final page = state.page;

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Users & Technicians',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 32,
                  letterSpacing: -0.8,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage accounts and create technicians who can start and complete appointments.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 15,
                ),
          ),
          const SizedBox(height: 20),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textMuted,
            indicatorColor: AppTheme.primaryBlue,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            unselectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            dividerColor: AppTheme.borderLight,
            tabs: const [
              Tab(text: 'All Users'),
              Tab(text: 'Technicians'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUsersTab(state, notifier, page),
                const TechniciansTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab(UsersState state, UsersNotifier notifier, PagedUsers? page) {
    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading users...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.load(resetPage: true),
      );
    }

    final isEmpty = page == null || page.items.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _UsersToolbar(
          searchController: _searchController,
          roleFilter: _roleFilter,
          activeFilter: _activeFilter,
          enabled: !state.isActionInProgress,
          hasFilters: _hasFilters,
          onSubmitted: _applyFilters,
          onClearSearch: () => _searchController.clear(),
          onRoleChanged: (value) {
            setState(() => _roleFilter = value);
            _applyFilters();
          },
          onActiveChanged: (value) {
            setState(() => _activeFilter = value);
            _applyFilters();
          },
          onReset: _resetFilters,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: isEmpty
              ? EmptyStateView(
                  title: 'No users found',
                  message: _hasFilters
                      ? 'No users match the selected filters.'
                      : 'There are no users to display yet.',
                  icon: Icons.people_outline,
                )
              : AdminDataCard(
                  isLoading: state.isLoading,
                  footer: AdminPaginationBar(
                    page: page.page,
                    pageSize: page.pageSize,
                    totalPages: page.totalPages,
                    totalCount: page.totalCount,
                    label: 'users',
                    onPrevious: page.page > 1 ? () => notifier.goToPage(page.page - 1) : null,
                    onNext: page.page < page.totalPages
                        ? () => notifier.goToPage(page.page + 1)
                        : null,
                  ),
                  rows: page.items.map((user) {
                    return _UserRow(
                      user: user,
                      isActionInProgress: state.isActionInProgress,
                      onEdit: () async {
                        final formData = await showUserFormDialog(
                          context: context,
                          user: user,
                        );
                        if (formData == null) {
                          return;
                        }
                        try {
                          await notifier.updateUser(user.id, formData);
                        } catch (_) {}
                      },
                      onToggleActive: () async {
                        final activate = !user.isActive;
                        final confirmed = await _confirmToggle(
                          context,
                          user: user,
                          activate: activate,
                        );
                        if (confirmed == true) {
                          try {
                            await notifier.setActive(user.id, active: activate);
                          } catch (_) {}
                        }
                      },
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class _UsersToolbar extends StatelessWidget {
  const _UsersToolbar({
    required this.searchController,
    required this.roleFilter,
    required this.activeFilter,
    required this.enabled,
    required this.hasFilters,
    required this.onSubmitted,
    required this.onClearSearch,
    required this.onRoleChanged,
    required this.onActiveChanged,
    required this.onReset,
  });

  final TextEditingController searchController;
  final String? roleFilter;
  final bool? activeFilter;
  final bool enabled;
  final bool hasFilters;
  final VoidCallback onSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onRoleChanged;
  final ValueChanged<bool?> onActiveChanged;
  final VoidCallback onReset;

  String? get _statusLabel {
    if (activeFilter == null) {
      return null;
    }
    return activeFilter! ? 'Active' : 'Inactive';
  }

  List<FilterPopoverOption<String?>> get _roleOptions => const [
        FilterPopoverOption<String?>(label: 'All roles', value: null),
        FilterPopoverOption<String?>(label: 'Customer', value: 'Customer'),
        FilterPopoverOption<String?>(label: 'Technician', value: 'Technician'),
        FilterPopoverOption<String?>(label: 'Admin', value: 'Admin'),
      ];

  List<FilterPopoverOption<bool?>> get _statusOptions => const [
        FilterPopoverOption<bool?>(label: 'All', value: null),
        FilterPopoverOption<bool?>(label: 'Active', value: true),
        FilterPopoverOption<bool?>(label: 'Inactive', value: false),
      ];

  @override
  Widget build(BuildContext context) {
    final hasSearch = searchController.text.isNotEmpty;

    final searchField = TextField(
      controller: searchController,
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Search by name or email...',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        prefixIcon: const Icon(Icons.search, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 40),
        suffixIcon: hasSearch
            ? IconButton(
                icon: const Icon(Icons.clear, size: 18),
                tooltip: 'Clear search',
                onPressed: onClearSearch,
              )
            : null,
        border: const OutlineInputBorder(),
      ),
    );

    final roleFilterButton = SizedBox(
      width: 160,
      child: DesktopFilterPopoverButton<String?>(
        placeholder: 'Role',
        selectedLabel: roleFilter,
        selectedValue: roleFilter,
        isActive: roleFilter != null,
        popoverTitle: 'Role',
        icon: Icons.badge_outlined,
        options: _roleOptions,
        onSelected: enabled ? onRoleChanged : (_) {},
      ),
    );

    final statusFilterButton = SizedBox(
      width: 150,
      child: DesktopFilterPopoverButton<bool?>(
        placeholder: 'Status',
        selectedLabel: _statusLabel,
        selectedValue: activeFilter,
        isActive: activeFilter != null,
        popoverTitle: 'Status',
        icon: Icons.toggle_on_outlined,
        options: _statusOptions,
        onSelected: enabled ? onActiveChanged : (_) {},
      ),
    );

    final resetButton = TextButton(
      onPressed: hasFilters && enabled ? onReset : null,
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.primaryBlue,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: const Text('Reset Filters'),
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 860) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 12),
                roleFilterButton,
                const SizedBox(width: 12),
                statusFilterButton,
                const Spacer(),
                resetButton,
              ],
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(width: 280, child: searchField),
              roleFilterButton,
              statusFilterButton,
              resetButton,
            ],
          );
        },
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({
    required this.user,
    required this.isActionInProgress,
    required this.onEdit,
    required this.onToggleActive,
  });

  final AdminUserItem user;
  final bool isActionInProgress;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  static final _dateFormat = DateFormat('dd MMM yyyy');

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return '?';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasCity = user.cityName != null && user.cityName!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppTheme.brandGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            _initials(user.fullName),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.fullName,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                user.email,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 13,
                    ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (hasCity) ...[
                    _MetaInfo(icon: Icons.location_on_outlined, text: user.cityName!),
                    const SizedBox(width: 14),
                  ],
                  _MetaInfo(
                    icon: Icons.event_outlined,
                    text: 'Joined ${_dateFormat.format(user.createdAt)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final role in user.roles)
              StatusChip(
                label: role,
                variant: role == 'Admin'
                    ? StatusChipVariant.purple
                    : role == 'Technician'
                        ? StatusChipVariant.info
                        : StatusChipVariant.neutral,
              ),
            StatusChip(
              label: user.isActive ? 'Active' : 'Inactive',
              variant:
                  user.isActive ? StatusChipVariant.success : StatusChipVariant.danger,
            ),
          ],
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Edit',
          onPressed: isActionInProgress ? null : onEdit,
          icon: const Icon(Icons.edit_outlined),
          color: AppTheme.textSecondary,
        ),
        IconButton(
          tooltip: user.isActive ? 'Deactivate' : 'Activate',
          onPressed: isActionInProgress ? null : onToggleActive,
          icon: Icon(
            user.isActive ? Icons.person_off_outlined : Icons.person_outline,
            color: user.isActive ? AppTheme.danger : AppTheme.success,
          ),
        ),
      ],
    );
  }
}

class _MetaInfo extends StatelessWidget {
  const _MetaInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textHint),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textHint,
              ),
        ),
      ],
    );
  }
}

Future<bool?> _confirmToggle(
  BuildContext context, {
  required AdminUserItem user,
  required bool activate,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(activate ? 'Activate user' : 'Deactivate user'),
      content: Text(
        activate
            ? 'Activate ${user.fullName}? They will be able to sign in again.'
            : 'Deactivate ${user.fullName}? They will not be able to sign in.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: activate
              ? null
              : FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
          child: Text(activate ? 'Activate' : 'Deactivate'),
        ),
      ],
    ),
  );
}
