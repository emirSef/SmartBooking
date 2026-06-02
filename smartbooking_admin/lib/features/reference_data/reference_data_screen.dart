import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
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
    _tabController = TabController(length: 2, vsync: this);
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
            'Manage service categories and cities used across the platform.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 15,
                ),
          ),
          const SizedBox(height: 20),
          TabBar(
            controller: _tabController,
            labelColor: AppTheme.primaryBlue,
            unselectedLabelColor: AppTheme.textMuted,
            indicatorColor: AppTheme.primaryBlue,
            tabs: const [
              Tab(text: 'Categories'),
              Tab(text: 'Cities'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _CategoriesTab(searchController: _categorySearchController),
                _CitiesTab(searchController: _citySearchController),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoriesProvider);
    final notifier = ref.read(categoriesProvider.notifier);
    final page = state.page;

    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading categories...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.load(resetPage: true),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReferenceToolbar(
          searchController: searchController,
          searchHint: 'Search categories...',
          isActionInProgress: state.isActionInProgress,
          createLabel: '+ New Category',
          onSearch: (value) => notifier.applyFilters(
            state.query.copyWith(search: value, page: 1),
          ),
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
          child: page == null || page.items.isEmpty
              ? const EmptyStateView(
                  title: 'No categories found',
                  message: 'Create a category or adjust your search.',
                  icon: Icons.category_outlined,
                )
              : _ReferenceTable(
                  isLoading: state.isLoading,
                  footer: _PaginationControls(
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

class _CitiesTab extends ConsumerWidget {
  const _CitiesTab({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(citiesProvider);
    final notifier = ref.read(citiesProvider.notifier);
    final page = state.page;

    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading cities...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.initialize(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReferenceToolbar(
          searchController: searchController,
          searchHint: 'Search cities...',
          isActionInProgress: state.isActionInProgress,
          createLabel: '+ New City',
          onSearch: (value) => notifier.applyFilters(
            state.query.copyWith(search: value, page: 1),
          ),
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
          child: page == null || page.items.isEmpty
              ? const EmptyStateView(
                  title: 'No cities found',
                  message: 'Create a city or adjust your search.',
                  icon: Icons.location_city_outlined,
                )
              : _ReferenceTable(
                  isLoading: state.isLoading,
                  footer: _PaginationControls(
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
                      primary: item.name,
                      secondary: item.countryName,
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

class _ReferenceToolbar extends StatelessWidget {
  const _ReferenceToolbar({
    required this.searchController,
    required this.searchHint,
    required this.isActionInProgress,
    required this.createLabel,
    required this.onSearch,
    required this.onCreate,
  });

  final TextEditingController searchController;
  final String searchHint;
  final bool isActionInProgress;
  final String createLabel;
  final ValueChanged<String> onSearch;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            onSubmitted: onSearch,
            decoration: InputDecoration(
              hintText: searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  onSearch('');
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        FilledButton(
          onPressed: isActionInProgress ? null : onCreate,
          child: Text(createLabel),
        ),
      ],
    );
  }
}

class _ReferenceTable extends StatelessWidget {
  const _ReferenceTable({
    required this.rows,
    required this.footer,
    required this.isLoading,
  });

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
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const Divider(height: 24),
                  itemBuilder: (context, index) => rows[index],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({
    required this.primary,
    required this.secondary,
    required this.isActive,
    required this.isActionInProgress,
    required this.onEdit,
    required this.onDelete,
  });

  final String primary;
  final String secondary;
  final bool isActive;
  final bool isActionInProgress;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                primary,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              if (secondary.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  secondary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                ),
              ],
            ],
          ),
        ),
        StatusChip(
          label: isActive ? 'Active' : 'Inactive',
          variant: isActive ? StatusChipVariant.success : StatusChipVariant.neutral,
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Edit',
          onPressed: isActionInProgress ? null : onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Delete',
          onPressed: isActionInProgress ? null : onDelete,
          icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
        ),
      ],
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final start = totalCount == 0 ? 0 : ((page - 1) * pageSize) + 1;
    final end = (page * pageSize).clamp(0, totalCount);

    return Row(
      children: [
        Text(
          totalCount == 0
              ? 'No $label to display'
              : 'Showing $start to $end of $totalCount $label',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
          label: const Text('Previous'),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          label: const Text('Next'),
        ),
      ],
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
