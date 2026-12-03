import 'package:flutter/foundation.dart';
import 'package:itqan/features/auth/domain/models/user_profile.dart';

enum AuthStatus { initial, unauthenticated, authenticated }

/// Domain-level authentication lifecycle events, fully decoupled from any backend SDK.
enum AuthSessionEvent {
  signedIn,
  signedOut,
  tokenRefreshed,
  userUpdated,
  other,
}

@immutable
class AuthState {
  final AuthStatus status;
  final UserProfile? profile;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    required this.status,
    this.profile,
    this.errorMessage,
    this.isLoading = false,
  });

  factory AuthState.initial() =>
      const AuthState(status: AuthStatus.initial, isLoading: true);

  factory AuthState.unauthenticated({String? errorMessage}) =>
      AuthState(status: AuthStatus.unauthenticated, errorMessage: errorMessage);

  factory AuthState.authenticated(
    UserProfile profile, {
    bool isLoading = false,
  }) => AuthState(
    status: AuthStatus.authenticated,
    profile: profile,
    isLoading: isLoading,
  );

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? profile,
    String? errorMessage,
    bool? isLoading,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          profile == other.profile &&
          errorMessage == other.errorMessage &&
          isLoading == other.isLoading;

  @override
  int get hashCode => Object.hash(status, profile, errorMessage, isLoading);

  @override
  String toString() {
    return 'AuthState(status: $status, profile: $profile, isLoading: $isLoading, error: $errorMessage)';
  }
}
