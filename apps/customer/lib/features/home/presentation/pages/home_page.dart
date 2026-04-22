import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/cars_provider.dart';
import '../widgets/brands_row.dart';
import '../widgets/car_brand.dart';
import '../widgets/car_cards.dart';
import '../widgets/category_chips.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carsAsync = ref.watch(carsHomeProvider);
    final filters = ref.watch(carFiltersProvider);
    final auth = ref.watch(authControllerProvider).valueOrNull;
    final user = auth is AuthSignedIn ? auth.user : null;
    final s = AppColors.of(context);

    return Scaffold(
      body: RefreshIndicator(
        color: s.brandPrimary,
        onRefresh: () async {
          ref.invalidate(carsHomeProvider);
          await ref.read(carsHomeProvider.future);
        },
        child: CustomScrollView(
          slivers: [
            // Header — avatar, greeting, notifications.
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: s.brandPrimarySoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: s.border, width: 0.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user?.firstName.substring(0, 1).toUpperCase() ?? 'G',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: s.brandPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: TextStyle(
                                fontSize: 12,
                                color: s.textTertiary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user != null
                                  ? 'Hi ${user.firstName} 👋'
                                  : 'Welcome 👋',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: 19),
                            ),
                          ],
                        ),
                      ),
                      _NotifBell(unread: 3),
                    ],
                  ),
                ),
              ),
            ),

            // Search pill + filter button.
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.go(Routes.explore),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: s.surface,
                            borderRadius: AppRadius.pillAll,
                            border: Border.all(color: s.border, width: 0.5),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.search_rounded,
                                  size: 20, color: s.textSecondary),
                              const SizedBox(width: 10),
                              Text(
                                'Search your car…',
                                style: TextStyle(
                                  fontSize: 13, color: s.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: s.surfaceInverted,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.tune_rounded,
                          size: 20, color: s.textInverted),
                    ),
                  ],
                ),
              ),
            ),

            // Top Brands.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: _SectionHeader(
                    title: 'Top Brands', onSeeAll: () {}),
              ),
            ),
            SliverToBoxAdapter(
              child: BrandsRow(
                selected: filters.brandId,
                onSelect: (brandId) {
                  final brand = brandId == null
                      ? null
                      : CarBrand.all.firstWhere((b) => b.id == brandId);
                  ref.read(carFiltersProvider.notifier).update(
                        (f) => f.copyWith(
                          brandId: brandId,
                          brandSearchTerm: brand?.searchTerm,
                          clearBrand: brandId == null,
                        ),
                      );
                },
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 14)),

            // Categories.
            SliverToBoxAdapter(
              child: CategoryChips(
                selected: filters.category,
                onSelect: (cat) {
                  ref.read(carFiltersProvider.notifier).update(
                        (f) => f.copyWith(
                          category: cat,
                          clearCategory: cat == null,
                        ),
                      );
                },
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Top Trends — horizontal carousel.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: _SectionHeader(
                    title: 'Top Trends', onSeeAll: () {}),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 250,
                child: carsAsync.when(
                  loading: () => _skeletonRow(),
                  error: (err, _) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: AppErrorView(
                      message: 'Could not load cars',
                      onRetry: () => ref.invalidate(carsHomeProvider),
                    ),
                  ),
                  data: (cars) {
                    if (cars.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'No cars match your filters.',
                            style: TextStyle(color: s.textSecondary),
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: cars.length.clamp(0, 5),
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => CarCardHorizontal(
                        car: cars[i],
                        onTap: () => context.push('/cars/${cars[i].id}'),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // Popular vehicles — vertical list.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: _SectionHeader(
                    title: 'Popular vehicles', onSeeAll: () {}),
              ),
            ),
            carsAsync.when(
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: 3,
                  itemBuilder: (_, __) =>
                      const AppCardSkeleton(height: 102),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                ),
              ),
              error: (_, __) => const SliverToBoxAdapter(
                child: SizedBox.shrink(),
              ),
              data: (cars) => SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: cars.length,
                  itemBuilder: (context, i) => CarCardVertical(
                    car: cars[i],
                    onTap: () => context.push('/cars/${cars[i].id}'),
                  ),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                ),
              ),
            ),

            // Bottom padding for the floating pill nav.
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }

  Widget _skeletonRow() => ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: 3,
        itemBuilder: (_, __) =>
            const SizedBox(width: 240, child: AppCardSkeleton(height: 230)),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
      );

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});
  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Row(
            children: [
              Text(
                'See all',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: s.textSecondary,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded,
                  size: 16, color: s.textSecondary),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotifBell extends StatelessWidget {
  const _NotifBell({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return GestureDetector(
      onTap: () {},
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: s.surface,
              shape: BoxShape.circle,
              border: Border.all(color: s.border, width: 0.5),
            ),
            child: Icon(Icons.notifications_rounded,
                size: 20, color: s.textPrimary),
          ),
          if (unread > 0)
            Positioned(
              top: -2, right: -2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                constraints:
                    const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: AppColors.red600,
                  shape: BoxShape.circle,
                  border: Border.all(color: s.background, width: 2),
                ),
                child: Center(
                  child: Text(
                    '$unread',
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
