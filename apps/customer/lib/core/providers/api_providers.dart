import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared token storage. The customer app only ever handles customer tokens,
/// so we hard-code the role here.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(role: 'customer');
});

/// The single Dio-wrapping API client used across all repositories.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(tokenStorage: ref.watch(tokenStorageProvider));
});

/// Per-domain API wrappers. These are thin facades — not repositories.
/// Repositories live under `features/*/data` and use these.
final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(apiClientProvider)),
);

final carApiProvider = Provider<CarApi>(
  (ref) => CarApi(ref.watch(apiClientProvider)),
);

final bookingApiProvider = Provider<BookingApi>(
  (ref) => BookingApi(ref.watch(apiClientProvider)),
);
