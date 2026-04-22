import 'package:freezed_annotation/freezed_annotation.dart';

part 'car.freezed.dart';
part 'car.g.dart';

enum CarCategory {
  @JsonValue('economy') economy,
  @JsonValue('suv') suv,
  @JsonValue('luxury') luxury,
  @JsonValue('van') van,
}

enum CarStatus {
  @JsonValue('draft') draft,
  @JsonValue('available') available,
  @JsonValue('unavailable') unavailable,
  @JsonValue('maintenance') maintenance,
}

@freezed
class CarPhoto with _$CarPhoto {
  const factory CarPhoto({
    required int id,
    required String url,
    required String type,
    @JsonKey(name: 'sort_order') @Default(0) int sortOrder,
  }) = _CarPhoto;

  factory CarPhoto.fromJson(Map<String, dynamic> json) =>
      _$CarPhotoFromJson(json);
}

@freezed
class CarVendor with _$CarVendor {
  const factory CarVendor({
    required int id,
    String? name,
    @JsonKey(name: 'business_name') String? businessName,
  }) = _CarVendor;

  factory CarVendor.fromJson(Map<String, dynamic> json) =>
      _$CarVendorFromJson(json);
}

@freezed
class Car with _$Car {
  const Car._();

  const factory Car({
    required int id,
    required String make,
    required String model,
    required int year,
    String? color,
    required CarCategory category,
    required int seats,
    required String transmission,
    @JsonKey(name: 'fuel_type') required String fuelType,
    @JsonKey(name: 'daily_rate_kobo') required int dailyRateKobo,
    @JsonKey(name: 'daily_rate_naira') required double dailyRateNaira,
    @JsonKey(defaultValue: 'NGN') @Default('NGN') String currency,
    @JsonKey(name: 'base_address') required String baseAddress,
    required CarStatus status,
    String? description,
    @JsonKey(name: 'average_rating') double? averageRating,
    @JsonKey(name: 'trip_count', defaultValue: 0) required int tripCount,
    @JsonKey(name: 'distance_m') double? distanceM,
    @Default([]) List<CarPhoto> photos,
    CarVendor? vendor,
  }) = _Car;

  factory Car.fromJson(Map<String, dynamic> json) => _$CarFromJson(json);

  String get displayName => '$make $model';

  /// Primary image URL — prefer the 'cover' photo, fall back to the first.
  String? get primaryPhotoUrl {
    if (photos.isEmpty) return null;
    final cover = photos.firstWhere(
      (p) => p.type == 'cover',
      orElse: () => photos.first,
    );
    return cover.url;
  }

  String get distanceLabel {
    if (distanceM == null) return '';
    final km = distanceM! / 1000;
    if (km < 1) return '${distanceM!.round()} m away';
    return '${km.toStringAsFixed(1)} km away';
  }
}
