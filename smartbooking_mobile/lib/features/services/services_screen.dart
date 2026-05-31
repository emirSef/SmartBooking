import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import 'providers/services_provider.dart';
import 'widgets/service_list_card.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({
    super.key,
    this.initialCategoryName,
  });

  final String? initialCategoryName;

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    Future.microtask(() {
      ref.read(servicesProvider(widget.initialCategoryName).notifier).loadServices();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    return ref.read(servicesProvider(widget.initialCategoryName).notifier).loadServices();
  }

  void _openDetails(String serviceId) {
    context.push('/services/$serviceId');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(servicesProvider(widget.initialCategoryName));
    final notifier = ref.read(servicesProvider(widget.initialCategoryName).notifier);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text(
          'Services',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: AppTheme.primaryBlue,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  controller: _searchController,
                  onChanged: notifier.updateSearch,
                  decoration: InputDecoration(
                    hintText: 'Search services...',
                    hintStyle: TextStyle(color: AppTheme.textMuted.withValues(alpha: 0.9)),
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.search, color: AppTheme.textMuted.withValues(alpha: 0.9)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.borderLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            if (state.categories.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ServiceCategoryChip(
                          label: 'All',
                          isSelected: state.query.categoryId == null,
                          onTap: () => notifier.selectCategory(null),
                        ),
                        for (final category in state.categories)
                          ServiceCategoryChip(
                            label: category.name,
                            isSelected: state.query.categoryId == category.id,
                            onTap: () => notifier.selectCategory(category.id),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            if (state.isLoading && state.filteredServices.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: AppLoadingState(),
              )
            else if (state.errorMessage != null && state.filteredServices.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: AppMessageCard(
                    icon: Icons.cloud_off_outlined,
                    message: state.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _refresh,
                  ),
                ),
              )
            else if (state.filteredServices.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: const AppMessageCard(
                    icon: Icons.search_off_outlined,
                    message: 'No services match your search or filters.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                sliver: SliverList.separated(
                  itemCount: state.filteredServices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final service = state.filteredServices[index];
                    return ServiceListCard(
                      service: service,
                      onTap: () => _openDetails(service.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
