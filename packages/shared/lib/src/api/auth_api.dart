import '../constants/api_endpoints.dart';
import '../models/user.dart';
import 'api_client.dart';

class RequestOtpResult {
  RequestOtpResult({
    required this.message,
    required this.expiresAt,
    required this.channels,
    required this.maskedDestinations,
  });

  final String message;
  final DateTime expiresAt;
  final List<String> channels;
  final Map<String, String> maskedDestinations;
}

class VerifyOtpResult {
  VerifyOtpResult({required this.token, required this.user});

  final String token;
  final User user;
}

class AuthApi {
  AuthApi(this._client);
  final ApiClient _client;

  Future<RequestOtpResult> requestCustomerOtp({
    required String phone,
    String? name,
    String? email,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.customerRequestOtp,
        data: {
          'phone': phone,
          if (name != null && name.isNotEmpty) 'name': name,
          if (email != null && email.isNotEmpty) 'email': email,
        },
      );

      final data = response.data as Map<String, dynamic>;
      return RequestOtpResult(
        message: data['message'] as String,
        expiresAt: DateTime.parse(data['expires_at'] as String),
        channels: List<String>.from(data['channels'] as List),
        maskedDestinations:
            Map<String, String>.from(data['sent_to'] as Map),
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<VerifyOtpResult> verifyCustomerOtp({
    required String phone,
    required String code,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiEndpoints.customerVerifyOtp,
        data: {'phone': phone, 'code': code},
      );

      final data = response.data as Map<String, dynamic>;
      return VerifyOtpResult(
        token: data['token'] as String,
        user: User.fromJson(data['user'] as Map<String, dynamic>),
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<User> me() async {
    try {
      final response = await _client.dio.get(ApiEndpoints.customerMe);
      return User.fromJson(
        (response.data as Map<String, dynamic>)['user'] as Map<String, dynamic>,
      );
    } catch (e) {
      throw _client.toApiError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiEndpoints.customerLogout);
    } catch (_) {
      // Best-effort — if it fails, the local token clear below still logs user out.
    }
    await _client.tokenStorage.clear();
  }
}
