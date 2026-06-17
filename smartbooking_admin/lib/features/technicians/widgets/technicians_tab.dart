import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/admin_list_table.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/status_chip.dart';
import '../../../shared/widgets/status_views.dart';
import '../models/technician_models.dart';
import '../providers/technicians_provider.dart';
import '../widgets/create_technician_dialog.dart';

class TechniciansTab extends ConsumerStatefulWidget {
  const TechniciansTab({super.key});

  @override
  ConsumerState<TechniciansTab> createState() => _TechniciansTabState();
}

class _TechniciansTabState extends ConsumerState<TechniciansTab> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    Future.microtask(() => ref.read(techniciansProvider.notifier).load(resetPage: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {}); // refresh clear-icon visibility
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applySearch);
  }

  void _applySearch() {
    ref.read(techniciansProvider.notifier).applyFilters(
          TechniciansQuery(search: _searchController.text, page: 1),
        );
  }

  Future<void> _openCreateDialog() async {
    final formData = await showCreateTechnicianDialog(
      context: context,
      repository: ref.read(techniciansRepositoryProvider),
    );

    if (formData == null || !mounted) {
      return;
    }

    try {
      await ref.read(techniciansProvider.notifier).create(formData);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TechniciansState>(techniciansProvider, (previous, next) {
      if (next.successMessage != null && next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: const Color(0xFF047857),
          ),
        );
        ref.read(techniciansProvider.notifier).clearMessages();
      } else if (next.errorMessage != null &&
          next.page != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
        ref.read(techniciansProvider.notifier).clearMessages();
      }
    });

    final state = ref.watch(techniciansProvider);
    final notifier = ref.read(techniciansProvider.notifier);
    final page = state.page;

    if (state.isLoading && page == null) {
      return const LoadingView(message: 'Loading technicians...');
    }

    if (state.errorMessage != null && page == null) {
      return ErrorView(
        message: state.errorMessage!,
        onRetry: () => notifier.load(resetPage: true),
      );
    }

    final hasSearch = _searchController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _applySearch(),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Search technicians by name or email...',
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    prefixIconConstraints:
                        const BoxConstraints(minWidth: 44, minHeight: 40),
                    suffixIcon: hasSearch
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            tooltip: 'Clear search',
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: state.isActionInProgress ? null : _openCreateDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('New Technician'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: page == null || page.items.isEmpty
              ? EmptyStateView(
                  title: 'No technicians found',
                  message: 'Create a technician to assign appointments.',
                  icon: Icons.engineering_outlined,
                  action: FilledButton(
                    onPressed: state.isActionInProgress ? null : _openCreateDialog,
                    child: const Text('+ New Technician'),
                  ),
                )
              : AdminDataCard(
                  isLoading: state.isLoading,
                  footer: AdminPaginationBar(
                    page: page.page,
                    pageSize: page.pageSize,
                    totalPages: page.totalPages,
                    totalCount: page.totalCount,
                    label: 'technicians',
                    onPrevious:
                        page.page > 1 ? () => notifier.goToPage(page.page - 1) : null,
                    onNext: page.page < page.totalPages
                        ? () => notifier.goToPage(page.page + 1)
                        : null,
                  ),
                  rows: page.items.map((technician) => _TechnicianRow(technician: technician)).toList(),
                ),
        ),
      ],
    );
  }
}

class _TechnicianRow extends StatelessWidget {
  const _TechnicianRow({required this.technician});

  final TechnicianListItem technician;

  static const _maxChips = 3;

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
    final hasCity = technician.cityName != null && technician.cityName!.trim().isNotEmpty;
    final visibleChips = technician.serviceNames.take(_maxChips).toList();
    final extra = technician.serviceNames.length - visibleChips.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            _initials(technician.fullName),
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
                technician.fullName,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  _MetaInfo(icon: Icons.email_outlined, text: technician.email),
                  if (hasCity) ...[
                    const SizedBox(width: 14),
                    _MetaInfo(
                      icon: Icons.location_on_outlined,
                      text: technician.cityName!,
                    ),
                  ],
                ],
              ),
              if (visibleChips.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final name in visibleChips)
                      StatusChip(label: name, variant: StatusChipVariant.info),
                    if (extra > 0)
                      StatusChip(
                        label: '+$extra more',
                        variant: StatusChipVariant.neutral,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            StatusChip(
              label: technician.isActive ? 'Active' : 'Inactive',
              variant: technician.isActive
                  ? StatusChipVariant.success
                  : StatusChipVariant.danger,
            ),
            const SizedBox(height: 10),
            _MetaInfo(
              icon: Icons.handyman_outlined,
              text: '${technician.serviceCount} '
                  '${technician.serviceCount == 1 ? 'service' : 'services'}',
            ),
            const SizedBox(height: 4),
            _MetaInfo(
              icon: Icons.schedule_rounded,
              text: '${technician.availabilityWindowCount} '
                  '${technician.availabilityWindowCount == 1 ? 'window' : 'windows'}',
            ),
          ],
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
