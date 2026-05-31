import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/admin_page_layout.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/status_views.dart';
import 'models/service_models.dart';
import 'providers/services_provider.dart';
import 'widgets/service_details_panel.dart';
import 'widgets/service_form_dialog.dart';
import 'widgets/services_filters.dart';
import 'widgets/services_table.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  static const _detailsPanelWidth = 380.0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(servicesProvider.notifier).initialize());
  }

  Future<void> _openCreateDialog() async {
    final state = ref.read(servicesProvider);
    final formData = await showServiceFormDialog(
      context: context,
      categories: state.categories,
    );

    if (formData == null || !mounted) {
      return;
    }

    try {
      await ref.read(servicesProvider.notifier).createService(formData);
    } catch (_) {
      // Error surfaced via snackbar listener.
    }
  }

  Future<void> _openEditDialog(ServiceItem service) async {
    final state = ref.read(servicesProvider);
    final formData = await showServiceFormDialog(
      context: context,
      categories: state.categories,
      service: service,
    );

    if (formData == null || !mounted) {
      return;
    }

    try {
      await ref.read(servicesProvider.notifier).updateService(service.id, formData);
    } catch (_) {
      // Error surfaced via snackbar listener.
    }
  }

  Future<void> _confirmDelete(ServiceItem service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Service'),
        content: Text(
          'Delete "${service.name}"? If it has linked appointments it will be deactivated instead.',
        ),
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

    if (confirmed == true && mounted) {
      try {
        await ref.read(servicesProvider.notifier).deleteService(service.id);
      } catch (_) {
        // Error surfaced via snackbar listener.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ServicesState>(servicesProvider, (previous, next) {
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: const Color(0xFF047857),
          ),
        );
        ref.read(servicesProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        ref.read(servicesProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(servicesProvider);
    final notifier = ref.read(servicesProvider.notifier);
    final page = state.page;
    final showDetails = state.selectedId != null;

    return AdminPageLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ServicesPageHeader(
            isActionInProgress: state.isActionInProgress,
            onCreate: _openCreateDialog,
          ),
          const SizedBox(height: 20),
          ServicesFilters(
            query: state.query,
            categories: state.categories,
            onApply: notifier.applyFilters,
            onClear: () => notifier.applyFilters(const ServicesQuery()),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMainContent(state, notifier, page),
                ),
                if (showDetails) ...[
                  const SizedBox(width: 20),
                  SizedBox(
                    width: _detailsPanelWidth,
                    child: ServiceDetailsPanel(
                      service: state.selectedService,
                      isLoading: state.isLoadingDetails,
                      isActionInProgress: state.isActionInProgress,
                      onClose: notifier.closeDetails,
                      onEdit: () {
                        final service = state.selectedService;
                        if (service != null) {
                          _openEditDialog(service);
                        }
                      },
                      onDelete: () {
                        final service = state.selectedService;
                        if (service != null) {
                          _confirmDelete(service);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    ServicesState state,
    ServicesNotifier notifier,
    PagedServices? page,
  ) {
    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading services...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.initialize(),
      );
    }

    if (page == null) {
      return const LoadingView();
    }

    if (page.items.isEmpty) {
      return const EmptyStateView(
        title: 'No services found',
        message: 'Try adjusting your filters or create a new service.',
        icon: Icons.handyman_outlined,
      );
    }

    return Stack(
      children: [
        ServicesTable(
          items: page.items,
          selectedId: state.selectedId,
          isActionInProgress: state.isActionInProgress,
          onView: (item) => notifier.viewDetails(item.id),
          onEdit: _openEditDialog,
          onDelete: _confirmDelete,
          footer: _PaginationControls(
            page: page.page,
            pageSize: page.pageSize,
            totalPages: page.totalPages,
            totalCount: page.totalCount,
            onPrevious: page.page > 1
                ? () => notifier.goToPage(page.page - 1)
                : null,
            onNext: page.page < page.totalPages
                ? () => notifier.goToPage(page.page + 1)
                : null,
          ),
        ),
        if (state.isLoading)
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

class _ServicesPageHeader extends StatelessWidget {
  const _ServicesPageHeader({
    required this.isActionInProgress,
    required this.onCreate,
  });

  final bool isActionInProgress;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Services Management',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 32,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create, edit and manage available service offerings.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 15,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: FilledButton(
            onPressed: isActionInProgress ? null : onCreate,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              minimumSize: const Size(0, 44),
            ),
            child: const Text('+ New Service'),
          ),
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
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageSize;
  final int totalPages;
  final int totalCount;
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
              ? 'No services to display'
              : 'Showing $start to $end of $totalCount services',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textMuted,
              ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
          label: const Text('Previous'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
          label: const Text('Next'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    );
  }
}
