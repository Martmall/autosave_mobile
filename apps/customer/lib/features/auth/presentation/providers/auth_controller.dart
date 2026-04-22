import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/api_providers.dart';

/// Tri-state auth status.
sealed class AuthState {
  const AuthState();
}

class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);
  final User user;
}

/// Top-level authentication state. Watched by the router to redirect between
/// the public (login/splash) and private (home/bookings) parts of the app.
class AuthController extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final token = await tokenStorage.read();

    if (token == null || token.isEmpty) {
      return const AuthSignedOut();
    }

    // Token present — validate by fetching /me. If the backend rejects,
    // the auth interceptor clears the token for us.
    try {
      final user = await ref.read(authApiProvider).me();
      return AuthSignedIn(user);
    } on ApiError {
      await tokenStorage.clear();
      return const AuthSignedOut();
    }
  }

  /// Called by the OTP verify screen after success.
  Future<void> setSignedIn({required String token, required User user}) async {
    await ref.read(tokenStorageProvider).write(token);
    state = AsyncData(AuthSignedIn(user));
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    await ref.read(authApiProvider).logout();
    state = const AsyncData(AuthSignedOut());
  }

  /// Re-fetches the current user — use after KYC completion or profile updates.
  Future<void> refreshUser() async {
    try {
      final user = await ref.read(authApiProvider).me();
      state = AsyncData(AuthSignedIn(user));
    } on ApiError {
      state = const AsyncData(AuthSignedOut());
    }
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthState>(AuthController.new);
