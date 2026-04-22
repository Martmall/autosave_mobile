import 'package:freezed_annotation/freezed_annotation.dart';

part 'paginated.freezed.dart';

/// Wraps a paginated list response from the Laravel API.
/// The backend returns: { "data": [...], "meta": {"current_page", "last_page", ...} }
@freezed
class Paginated<T> with _$Paginated<T> {
  const factory Paginated({
    required List<T> data,
    required int currentPage,
    required int lastPage,
    required int perPage,
    required int total,
  }) = _Paginated<T>;

  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) {
    final rawData = json['data'] as List<dynamic>;
    final meta = json['meta'] as Map<String, dynamic>? ?? {};

    return Paginated<T>(
      data: rawData.map(fromJsonT).toList(),
      currentPage: (meta['current_page'] as int?) ?? 1,
      lastPage: (meta['last_page'] as int?) ?? 1,
      perPage: (meta['per_page'] as int?) ?? rawData.length,
      total: (meta['total'] as int?) ?? rawData.length,
    );
  }
}
