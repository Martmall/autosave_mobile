import 'dart:async';

import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_states.dart';
import '../widgets/car_cards.dart';
import '../widgets/category_chips.dart';

/// Query string filter state — separate from the home feed filters so the
/// user's home filters don't get overwritten when they use Explore.
class ExploreFilters {
  const ExploreFilters({this.query = '', this.category});
  final String query;
  final CarCategory? category;

  ExploreFilters copyWith({
    String? query,
    CarCategory? category,
    bool clearCategory = false,
  }) =>
      ExploreFilters(
        query: query ?? this.query,
        category: clearCategory ? null : (category ?? this.category),
      );
}

final exploreFiltersProvider =
    StateProvider<ExploreFilters>((_) => const ExploreFilters());

final exploreCarsProvider =
    FutureProvider.autoDispose<List<Car>>((ref) async {
  final f = ref.watch(exploreFiltersProvider);
  final result = await ref.read(carApiProvider).list(
        category: f.category,
        search: f.query.isEmpty ? null : f.query,
        perPage: 20,
      );
  return result.data;
});

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    // Debounce by 300ms so we don't fire a request on every keystroke.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref
          .read(exploreFiltersProvider.notifier)
          .update((f) => f.copyWith(query: value.trim()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    final filters = ref.watch(exploreFiltersProvider);
    final async = ref.watch(exploreCarsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Text(
                    'Explore',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ],
              ),
            ),

            // Search box.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by brand, model, location…',
                  prefixIcon: Icon(
                    Icons.search_rounded, size: 20, color: s.textSecondary,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: s.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onSearchChanged('');
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Category row.
            CategoryChips(
              selected: filters.category,
              onSelect: (cat) =>
                  ref.read(exploreFiltersProvider.notifier).update(
                        (f) => f.copyWith(
                          category: cat,
                          clearCategory: cat == null,
                        ),
                      ),
            ),

            const SizedBox(height: 16),

            // Results.
            Expanded(
              child: async.when(
                loading: () => ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  itemCount: 5,
                  itemBuilder: (_, __) =>
                      const AppCardSkeleton(height: 102),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                ),
                error: (e, _) => AppErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(exploreCarsProvider),
                ),
                data: (cars) {
                  if (cars.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(
                                color: s.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search_off_rounded,
                                size: 32, color: s.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No cars found',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try a different search or clear your filters.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: cars.length,
                    itemBuilder: (context, i) => CarCardVertical(
                      car: cars[i],
                      onTap: () =>
                          context.push('/cars/${cars[i].id}'),
                    ),
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 12),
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
