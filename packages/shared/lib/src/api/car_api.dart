import '../constants/api_endpoints.dart';
import '../models/car.dart';
import '../models/paginated.dart';
import 'api_client.dart';

class CarApi {
  CarApi(this._client);
  final ApiClient _client;

  Future<Paginated<Car>> list({
    CarCategory? category,
    double? lat,
    double? lng,
    double? radiusKm,
    int? minSeats,
    double? maxPriceNaira,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiEndpoints.cars,
        queryParameters: {
          if (category != null)
            'category': category.toString().split('.').last,
          if (lat != null) 'lat': lat,
          if (lng != null) 'lng': lng,
          if (radiusKm != null) 'radius_km': radiusKm,
          if (minSeats != null) 'min_seats': minSeats,
          if (maxPriceNaira != null) 'max_price_naira': maxPriceNaira,
          if (search != null && search.isNotEmpty) 'q': search,
          'page': page,
          'per_page': perPage,
        },
      );

      return Paginated.fromJson(
        response.data as Map<String, dynamic>,
        (j) => Car.fromJson(j as Map<String, dynamic>),
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<Car> get(int id) async {
    try {
      final response = await _client.dio.get(ApiEndpoints.car(id));
      return Car.fromJson(
        (response.data as Map<String, dynamic>)['data']
            as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }
}
