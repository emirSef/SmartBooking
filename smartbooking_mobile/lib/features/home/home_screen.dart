import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/app_ui.dart';
import '../auth/providers/auth_provider.dart';
import '../services/models/service_models.dart';
import 'models/home_models.dart';
import 'providers/home_provider.dart';
import 'widgets/ai_assistant_card.dart';
import 'widgets/category_tile.dart';
import 'widgets/home_header.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/popular_slot_chip.dart';
import 'widgets/recommendation_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedSlotIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeProvider.notifier).loadRecommendations());
  }

  Future<void> _refresh() {
    return ref.read(homeProvider.notifier).loadRecommendations();
  }

  void _openServiceDetails(String serviceId) {
    context.push('/services/$serviceId');
  }

  void _openServices({String? category}) {
    final uri = category == null
        ? '/services'
        : '/services?category=${Uri.encodeComponent(category)}';
    context.push(uri);
  }

  void _onBookNow(ServiceItem service) {
    context.push('/booking/${service.id}');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final homeState = ref.watch(homeProvider);
    final firstName = session?.firstName ?? 'there';

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HomeHeader(
              firstName: firstName,
              onNotifications: () => context.push('/notifications'),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refresh,
                color: AppTheme.primaryBlue,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, $firstName',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Book trusted repair services in minutes.',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                            ),
                            const SizedBox(height: 18),
                            HomeSearchBar(onTap: () => _openServices()),
                            const SizedBox(height: 16),
                            AiAssistantCard(
                              onAskAssistant: () => context.go('/chatbot'),
                            ),
                            const SizedBox(height: 22),
                            const AppSectionTitle(title: 'Categories'),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.05,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final category = homeCategories[index];
                            return CategoryTile(
                              category: category,
                              onTap: () => _openServices(category: category.label),
                            );
                          },
                          childCount: homeCategories.length,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: AppSectionTitle(
                          title: 'Recommended for you',
                          trailing: Icon(
                            Icons.auto_awesome,
                            size: 18,
                            color: AppTheme.accentPurple.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _RecommendationsSection(
                          state: homeState,
                          onRetry: _refresh,
                          onBookNow: _onBookNow,
                          onOpenDetails: _openServiceDetails,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: const AppSectionTitle(title: 'Popular Time Slots'),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      sliver: SliverToBoxAdapter(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < popularTimeSlots.length; i++)
                              PopularSlotChip(
                                label: popularTimeSlots[i].label,
                                isSelected: _selectedSlotIndex == i,
                                onTap: () => setState(() => _selectedSlotIndex = i),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationsSection extends StatelessWidget {
  const _RecommendationsSection({
    required this.state,
    required this.onRetry,
    required this.onBookNow,
    required this.onOpenDetails,
  });

  final HomeState state;
  final Future<void> Function() onRetry;
  final ValueChanged<ServiceItem> onBookNow;
  final ValueChanged<String> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading && state.services.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: AppLoadingState(),
      );
    }

    if (state.errorMessage != null && state.services.isEmpty) {
      return AppMessageCard(
        icon: Icons.cloud_off_outlined,
        message: state.errorMessage!,
        actionLabel: 'Retry',
        onAction: onRetry,
      );
    }

    if (state.services.isEmpty) {
      return const AppMessageCard(
        icon: Icons.inventory_2_outlined,
        message: 'No services available right now. Check back soon.',
      );
    }

    return Column(
      children: [
        for (var i = 0; i < state.services.take(4).length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          RecommendationCard(
            service: state.services[i],
            onTap: () => onOpenDetails(state.services[i].id),
            onBookNow: () => onBookNow(state.services[i]),
          ),
        ],
      ],
    );
  }
}
