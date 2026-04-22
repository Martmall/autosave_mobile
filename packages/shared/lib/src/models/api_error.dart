import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_error.freezed.dart';

/// Represents a structured error response from the DriveHub API.
///
/// The backend returns errors with a code and optional context, e.g.:
///   { "message": "...", "code": "kyc_required", "context": {...} }
///
/// The `code` lets us show specific, actionable messages to the user
/// instead of a generic "something went wrong."
@freezed
class ApiError with _$ApiError {
  const ApiError._();

  const factory ApiError({
    required String message,
    String? code,
    Map<String, dynamic>? context,
    int? httpStatus,
  }) = _ApiError;

  factory ApiError.network() =>
      const ApiError(message: 'No internet connection.', code: 'network');

  factory ApiError.timeout() =>
      const ApiError(message: 'Request timed out. Try again.', code: 'timeout');

  factory ApiError.unknown() =>
      const ApiError(message: 'Something went wrong. Please try again.');

  /// User-facing label tailored to the error code, with fallbacks.
  String get userFacingMessage {
    switch (code) {
      case 'kyc_required':
        return 'Please verify your identity (NIN) before booking.';
      case 'rate_limited':
        final seconds = context?['retry_after_seconds'] as int?;
        return seconds != null
            ? 'Too many attempts. Try again in ${seconds}s.'
            : 'Too many attempts. Please wait a moment.';
      case 'slot_taken':
        return 'Sorry, this car was just booked for that time. Pick another slot.';
      case 'expired_or_missing':
        return 'Your code expired. Request a new one.';
      case 'incorrect_code':
        final remaining = context?['attempts_remaining'] as int?;
        return remaining != null
            ? 'Incorrect code. $remaining attempt(s) left.'
            : 'Incorrect code.';
      case 'max_attempts_reached':
        return 'Too many wrong attempts. Request a new code.';
      default:
        return message;
    }
  }
}
