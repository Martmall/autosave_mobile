import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/api_providers.dart';

class CarFilters {
  const CarFilters({this.category, this.brandId, this.brandSearchTerm});

  final CarCategory? category;

  /// UI-level brand identifier (from CarBrand.id).
  final String? brandId;

  /// The search term sent to the backend — typically the brand's `make` name.
  final String? brandSearchTerm;

  CarFilters copyWith({
    CarCategory? category,
    String? brandId,
    String? brandSearchTerm,
    bool clearCategory = false,
    bool clearBrand = false,
  }) => CarFilters(
        category: clearCategory ? null : (category ?? this.category),
        brandId: clearBrand ? null : (brandId ?? this.brandId),
        brandSearchTerm:
            clearBrand ? null : (brandSearchTerm ?? this.brandSearchTerm),
      );
}

final carFiltersProvider =
    StateProvider<CarFilters>((ref) => const CarFilters());

/// Home feed — returns top 12 cars matching current filters.
final carsHomeProvider =
    FutureProvider.autoDispose<List<Car>>((ref) async {
  final filters = ref.watch(carFiltersProvider);
  final result = await ref.read(carApiProvider).list(
        category: filters.category,
        search: filters.brandSearchTerm,
        perPage: 12,
      );
  return result.data;
});
