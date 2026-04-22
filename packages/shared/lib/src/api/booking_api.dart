import '../constants/api_endpoints.dart';
import '../models/booking.dart';
import '../models/paginated.dart';
import 'api_client.dart';

class BookingApi {
  BookingApi(this._client);
  final ApiClient _client;

  Future<Paginated<Booking>> list({
    BookingState? state,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _client.dio.get(
        ApiEndpoints.bookings,
        queryParameters: {
          if (state != null) 'state': state.toString().split('.').last,
          'page': page,
          'per_page': perPage,
        },
      );

      return Paginated.fromJson(
        response.data as Map<String, dynamic>,
        (j) => Booking.fromJson(j as Map<String, dynamic>),
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<Booking> get(int id) async {
    try {
      final response = await _client.dio.get(ApiEndpoints.booking(id));
      return Booking.fromJson(
        (response.data as Map<String, dynamic>)['data']
            as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<Booking> create({
    required int carId,
    required DateTime startAt,
    required DateTime endAt,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.bookings,
        data: {
          'car_id': carId,
          'start_at': startAt.toUtc().toIso8601String(),
          'end_at': endAt.toUtc().toIso8601String(),
        },
      );
      return Booking.fromJson(
        (response.data as Map<String, dynamic>)['data']
            as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<Booking> cancel(int id, {String? reason}) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.cancelBooking(id),
        data: reason != null ? {'reason': reason} : {},
      );
      return Booking.fromJson(
        (response.data as Map<String, dynamic>)['data']
            as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<Booking> endTrip(int id) async {
    try {
      final response = await _client.dio.post(ApiEndpoints.endTrip(id));
      return Booking.fromJson(
        (response.data as Map<String, dynamic>)['data']
            as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }
}
