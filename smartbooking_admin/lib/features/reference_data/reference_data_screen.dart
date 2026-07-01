import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_list_table.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/desktop_filter_popover.dart';
import '../../shared/widgets/status_chip.dart';
import '../../shared/widgets/status_views.dart';
import 'models/reference_data_models.dart';
import 'providers/reference_data_provider.dart';
import 'widgets/category_form_dialog.dart';
import 'widgets/city_form_dialog.dart';

class ReferenceDataScreen extends ConsumerStatefulWidget {
  const ReferenceDataScreen({super.key});

  @override
  ConsumerState<ReferenceDataScreen> createState() => _ReferenceDataScreenState();
}

class _ReferenceDataScreenState extends ConsumerState<ReferenceDataScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _categorySearchController = TextEditingController();
  final _citySearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      ref.read(categoriesProvider.notifier).load(resetPage: true);
      ref.read(citiesProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _categorySearchController.dispose();
    _citySearchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : const Color(0xFF047857),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CategoriesState>(categoriesProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        _showSnackBar(next.successMessage!, isError: false);
        ref.read(categoriesProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        _showSnackBar(next.errorMessage!, isError: true);
        ref.read(categoriesProvider.notifier).clearMessages();
      }
    });

    ref.listen<CitiesState>(citiesProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        _showSnackBar(next.successMessage!, isError: false);
        ref.read(citiesProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        _showSnackBar(next.errorMessage!, isError: true);
        ref.read(citiesProvider.notifier).clearMessages();
      }
    });

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reference Data',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 32,
                  letterSpacing: -0.8,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage lookup data used across services, appointments and customer profiles.',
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
              Tab(text: 'Categories'),
              Tab(text: 'Cities'),
              Tab(text: 'System Lookups'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _CategoriesTab(searchController: _categorySearchController),
                _CitiesTab(searchController: _citySearchController),
                const _SystemLookupsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesTab extends ConsumerStatefulWidget {
  const _CategoriesTab({required this.searchController});

  final TextEditingController searchController;

  @override
  ConsumerState<_CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends ConsumerState<_CategoriesTab> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // refresh clear-icon visibility
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applySearch);
  }

  void _applySearch() {
    final notifier = ref.read(categoriesProvider.notifier);
    final query = ref.read(categoriesProvider).query;
    notifier.applyFilters(
      query.copyWith(search: widget.searchController.text, page: 1),
    );
  }

  void _applyStatus(bool? value) {
    final notifier = ref.read(categoriesProvider.notifier);
    final query = ref.read(categoriesProvider).query;
    notifier.applyFilters(
      query.copyWith(isActive: value, clearActive: value == null, page: 1),
    );
  }

  void _resetFilters() {
    _debounce?.cancel();
    widget.searchController.clear();
    ref.read(categoriesProvider.notifier).applyFilters(const ReferenceQuery());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(categoriesProvider);
    final notifier = ref.read(categoriesProvider.notifier);
    final page = state.page;

    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading reference data...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.load(resetPage: true),
      );
    }

    final hasFilters = widget.searchController.text.trim().isNotEmpty ||
        state.query.isActive != null;
    final isEmpty = page == null || page.items.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReferenceToolbar(
          searchController: widget.searchController,
          searchHint: 'Search categories...',
          statusValue: state.query.isActive,
          enabled: !state.isActionInProgress,
          hasFilters: hasFilters,
          createLabel: 'New Category',
          createIcon: Icons.add_rounded,
          onSearchSubmitted: _applySearch,
          onClearSearch: () => widget.searchController.clear(),
          onStatusChanged: _applyStatus,
          onReset: _resetFilters,
          onCreate: () async {
            final formData = await showCategoryFormDialog(context: context);
            if (formData == null) {
              return;
            }
            try {
              await notifier.create(formData);
            } catch (_) {}
          },
        ),
        const SizedBox(height: 16),
        Expanded(
          child: isEmpty
              ? EmptyStateView(
                  title: 'No categories found',
                  message: hasFilters
                      ? 'No records match the selected filters.'
                      : 'Create a category to group repair services.',
                  icon: Icons.category_outlined,
                )
              : _ReferenceListCard(
                  title: 'Service Categories',
                  subtitle: 'Manage categories used to group repair services.',
                  count: page.totalCount,
                  countLabel: 'categories',
                  isLoading: state.isLoading,
                  footer: AdminPaginationBar(
                    page: page.page,
                    pageSize: page.pageSize,
                    totalPages: page.totalPages,
                    totalCount: page.totalCount,
                    label: 'categories',
                    onPrevious: page.page > 1 ? () => notifier.goToPage(page.page - 1) : null,
                    onNext: page.page < page.totalPages
                        ? () => notifier.goToPage(page.page + 1)
                        : null,
                  ),
                  rows: page.items.map((item) {
                    return _ReferenceRow(
                      leadingIcon: Icons.category_rounded,
                      primary: item.name,
                      secondary: item.description,
                      isActive: item.isActive,
                      isActionInProgress: state.isActionInProgress,
                      onEdit: () async {
                        final formData = await showCategoryFormDialog(
                          context: context,
                          category: item,
                        );
                        if (formData == null) {
                          return;
                        }
                        try {
                          await notifier.update(item.id, formData);
                        } catch (_) {}
                      },
                      onDelete: () async {
                        final confirmed = await _confirmDelete(
                          context,
                          title: 'Delete Category',
                          message:
                              'Delete "${item.name}"? If it has linked services it will be deactivated instead.',
                        );
                        if (confirmed == true) {
                          try {
                            await notifier.delete(item.id);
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

class _CitiesTab extends ConsumerStatefulWidget {
  const _CitiesTab({required this.searchController});

  final TextEditingController searchController;

  @override
  ConsumerState<_CitiesTab> createState() => _CitiesTabState();
}

class _CitiesTabState extends ConsumerState<_CitiesTab> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.searchController.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // refresh clear-icon visibility
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applySearch);
  }

  void _applySearch() {
    final notifier = ref.read(citiesProvider.notifier);
    final query = ref.read(citiesProvider).query;
    notifier.applyFilters(
      query.copyWith(search: widget.searchController.text, page: 1),
    );
  }

  void _applyStatus(bool? value) {
    final notifier = ref.read(citiesProvider.notifier);
    final query = ref.read(citiesProvider).query;
    notifier.applyFilters(
      query.copyWith(isActive: value, clearActive: value == null, page: 1),
    );
  }

  void _resetFilters() {
    _debounce?.cancel();
    widget.searchController.clear();
    ref.read(citiesProvider.notifier).applyFilters(const ReferenceQuery());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(citiesProvider);
    final notifier = ref.read(citiesProvider.notifier);
    final page = state.page;

    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading reference data...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.initialize(),
      );
    }

    final hasFilters = widget.searchController.text.trim().isNotEmpty ||
        state.query.isActive != null;
    final isEmpty = page == null || page.items.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReferenceToolbar(
          searchController: widget.searchController,
          searchHint: 'Search cities...',
          statusValue: state.query.isActive,
          enabled: !state.isActionInProgress,
          hasFilters: hasFilters,
          createLabel: 'New City',
          createIcon: Icons.add_rounded,
          onSearchSubmitted: _applySearch,
          onClearSearch: () => widget.searchController.clear(),
          onStatusChanged: _applyStatus,
          onReset: _resetFilters,
          onCreate: () async {
            final formData = await showCityFormDialog(
              context: context,
              countries: state.countries,
            );
            if (formData == null) {
              return;
            }
            try {
              await notifier.create(formData);
            } catch (_) {}
          },
        ),
        const SizedBox(height: 16),
        Expanded(
          child: isEmpty
              ? EmptyStateView(
                  title: 'No cities found',
                  message: hasFilters
                      ? 'No records match the selected filters.'
                      : 'Create a city to use during registration and profiles.',
                  icon: Icons.location_city_outlined,
                )
              : _ReferenceListCard(
                  title: 'Cities',
                  subtitle:
                      'Manage cities available during registration and customer profiles.',
                  count: page.totalCount,
                  countLabel: 'cities',
                  isLoading: state.isLoading,
                  footer: AdminPaginationBar(
                    page: page.page,
                    pageSize: page.pageSize,
                    totalPages: page.totalPages,
                    totalCount: page.totalCount,
                    label: 'cities',
                    onPrevious: page.page > 1 ? () => notifier.goToPage(page.page - 1) : null,
                    onNext: page.page < page.totalPages
                        ? () => notifier.goToPage(page.page + 1)
                        : null,
                  ),
                  rows: page.items.map((item) {
                    return _ReferenceRow(
                      leadingIcon: Icons.location_city_rounded,
                      primary: item.name,
                      secondary: item.countryName,
                      secondaryIcon: Icons.public_rounded,
                      isActive: item.isActive,
                      isActionInProgress: state.isActionInProgress,
                      onEdit: () async {
                        final formData = await showCityFormDialog(
                          context: context,
                          countries: state.countries,
                          city: item,
                        );
                        if (formData == null) {
                          return;
                        }
                        try {
                          await notifier.update(item.id, formData);
                        } catch (_) {}
                      },
                      onDelete: () async {
                        final confirmed = await _confirmDelete(
                          context,
                          title: 'Delete City',
                          message:
                              'Delete "${item.name}"? If it has linked users it will be deactivated instead.',
                        );
                        if (confirmed == true) {
                          try {
                            await notifier.delete(item.id);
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

/// Read-only view of system-managed lookups. Countries, appointment statuses,
/// payment statuses, payment methods and roles drive backend business rules and
/// are intentionally not editable from the admin UI.
class _SystemLookupsTab extends ConsumerWidget {
  const _SystemLookupsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lookupsAsync = ref.watch(systemLookupsProvider);

    return lookupsAsync.when(
      loading: () => const LoadingView(message: 'Loading system lookups...'),
      error: (error, _) => ErrorView(
        message: error.toString(),
        onRetry: () => ref.invalidate(systemLookupsProvider),
      ),
      data: (lookups) {
        final system = lookups.system;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 18, color: AppTheme.primaryBlue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'These values are system-managed and drive business rules '
                        '(booking flow, payments, permissions). They are shown here '
                        'read-only and cannot be edited from the admin app.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ReadOnlyLookupCard(
                title: 'Countries',
                subtitle: 'Available countries used when defining cities.',
                icon: Icons.public_rounded,
                rows: [
                  for (final country in lookups.countries)
                    _ReadOnlyLookupRow(
                      primary: country.name,
                      secondary: country.isoCode,
                      isActive: country.isActive,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _ReadOnlyLookupCard(
                title: 'Appointment Statuses',
                subtitle: 'Lifecycle states an appointment can move through.',
                icon: Icons.event_available_outlined,
                rows: [
                  for (final item in system.appointmentStatuses)
                    _ReadOnlyLookupRow(
                      primary: item.name,
                      secondary: item.code,
                      isActive: item.isActive,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _ReadOnlyLookupCard(
                title: 'Payment Methods',
                subtitle: 'Supported ways customers can pay for a booking.',
                icon: Icons.credit_card_outlined,
                rows: [
                  for (final item in system.paymentMethods)
                    _ReadOnlyLookupRow(
                      primary: item.name,
                      secondary: item.code,
                      isActive: item.isActive,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _ReadOnlyLookupCard(
                title: 'Payment Statuses',
                subtitle: 'States a payment can be in.',
                icon: Icons.receipt_long_outlined,
                rows: [
                  for (final item in system.paymentStatuses)
                    _ReadOnlyLookupRow(
                      primary: item.name,
                      secondary: item.code,
                      isActive: item.isActive,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _ReadOnlyLookupCard(
                title: 'Roles',
                subtitle: 'Account roles that control access across the platform.',
                icon: Icons.badge_outlined,
                rows: [
                  for (final item in system.roles)
                    _ReadOnlyLookupRow(
                      primary: item.name,
                      secondary: item.code,
                      isActive: item.isActive,
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}

class _ReadOnlyLookupCard extends StatelessWidget {
  const _ReadOnlyLookupCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.rows,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: AppTheme.primaryBlue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const StatusChip(
                  label: 'Read-only',
                  variant: StatusChipVariant.neutral,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Text(
                'No values available.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textMuted,
                    ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) const Divider(height: 1, indent: 12, endIndent: 12),
                    rows[i],
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ReadOnlyLookupRow extends StatelessWidget {
  const _ReadOnlyLookupRow({
    required this.primary,
    required this.secondary,
    required this.isActive,
  });

  final String primary;
  final String secondary;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final hasSecondary = secondary.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  primary,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (hasSecondary) ...[
                  const SizedBox(height: 2),
                  Text(
                    secondary,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusChip(
            label: isActive ? 'Active' : 'Inactive',
            variant: isActive ? StatusChipVariant.success : StatusChipVariant.neutral,
          ),
        ],
      ),
    );
  }
}

class _ReferenceToolbar extends StatelessWidget {
  const _ReferenceToolbar({
    required this.searchController,
    required this.searchHint,
    required this.statusValue,
    required this.enabled,
    required this.hasFilters,
    required this.createLabel,
    required this.createIcon,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.onStatusChanged,
    required this.onReset,
    required this.onCreate,
  });

  final TextEditingController searchController;
  final String searchHint;
  final bool? statusValue;
  final bool enabled;
  final bool hasFilters;
  final String createLabel;
  final IconData createIcon;
  final VoidCallback onSearchSubmitted;
  final VoidCallback onClearSearch;
  final ValueChanged<bool?> onStatusChanged;
  final VoidCallback onReset;
  final VoidCallback onCreate;

  String? get _statusLabel {
    if (statusValue == null) {
      return null;
    }
    return statusValue! ? 'Active' : 'Inactive';
  }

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
      onSubmitted: (_) => onSearchSubmitted(),
      decoration: InputDecoration(
        isDense: true,
        hintText: searchHint,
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

    final statusFilterButton = SizedBox(
      width: 150,
      child: DesktopFilterPopoverButton<bool?>(
        placeholder: 'Status',
        selectedLabel: _statusLabel,
        selectedValue: statusValue,
        isActive: statusValue != null,
        popoverTitle: 'Status',
        icon: Icons.toggle_on_outlined,
        options: _statusOptions,
        onSelected: enabled ? onStatusChanged : (_) {},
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

    final createButton = FilledButton.icon(
      onPressed: enabled ? onCreate : null,
      icon: Icon(createIcon, size: 18),
      label: Text(createLabel),
      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
    );

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 820) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 12),
                statusFilterButton,
                const SizedBox(width: 8),
                resetButton,
                const SizedBox(width: 12),
                createButton,
              ],
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(width: 260, child: searchField),
              statusFilterButton,
              resetButton,
              createButton,
            ],
          );
        },
      ),
    );
  }
}

class _ReferenceListCard extends StatelessWidget {
  const _ReferenceListCard({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.countLabel,
    required this.rows,
    required this.footer,
    required this.isLoading,
  });

  final String title;
  final String subtitle;
  final int count;
  final String countLabel;
  final List<Widget> rows;
  final Widget footer;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$count $countLabel',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 12, endIndent: 12),
                  itemBuilder: (context, index) => rows[index],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: footer,
              ),
            ],
          ),
        ),
        if (isLoading)
          const Positioned(
            top: 12,
            right: 12,
            child: AppCard(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReferenceRow extends StatefulWidget {
  const _ReferenceRow({
    required this.leadingIcon,
    required this.primary,
    required this.secondary,
    required this.isActive,
    required this.isActionInProgress,
    required this.onEdit,
    required this.onDelete,
    this.secondaryIcon,
  });

  final IconData leadingIcon;
  final String primary;
  final String secondary;
  final IconData? secondaryIcon;
  final bool isActive;
  final bool isActionInProgress;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_ReferenceRow> createState() => _ReferenceRowState();
}

class _ReferenceRowState extends State<_ReferenceRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hasSecondary = widget.secondary.trim().isNotEmpty;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: _hovered ? AppTheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(widget.leadingIcon, size: 20, color: AppTheme.primaryBlue),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.primary,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (hasSecondary) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (widget.secondaryIcon != null) ...[
                          Icon(widget.secondaryIcon, size: 14, color: AppTheme.textHint),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            widget.secondary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            StatusChip(
              label: widget.isActive ? 'Active' : 'Inactive',
              variant: widget.isActive
                  ? StatusChipVariant.success
                  : StatusChipVariant.neutral,
            ),
            const SizedBox(width: 12),
            _RowActionButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit',
              onPressed: widget.isActionInProgress ? null : widget.onEdit,
            ),
            const SizedBox(width: 8),
            _RowActionButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete',
              color: AppTheme.danger,
              onPressed: widget.isActionInProgress ? null : widget.onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _RowActionButton extends StatelessWidget {
  const _RowActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final foreground = (color ?? AppTheme.textSecondary)
        .withValues(alpha: enabled ? 1 : 0.4);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
          side: const BorderSide(color: AppTheme.borderLight),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 18, color: foreground),
          ),
        ),
      ),
    );
  }
}

Future<bool?> _confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
