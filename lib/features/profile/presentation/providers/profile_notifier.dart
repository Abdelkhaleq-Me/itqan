import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/features/auth/presentation/providers/auth_provider.dart';
import 'package:itqan/features/profile/data/profile_repository.dart';

class ProfileState {
  final bool isLoading;
  final bool isUploadingAvatar;
  final String? errorMessage;
  final String? successMessage;

  const ProfileState({
    this.isLoading = false,
    this.isUploadingAvatar = false,
    this.errorMessage,
    this.successMessage,
  });

  ProfileState copyWith({
    bool? isLoading,
    bool? isUploadingAvatar,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ProfileState(
      isLoading: isLoading ?? this.isLoading,
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref _ref;
  final ProfileRepository _repository;

  ProfileNotifier(this._ref, this._repository) : super(const ProfileState());

  Future<bool> saveProfile({
    required String fullName,
    required String username,
    String? phone,
    String? bio,
    String? whatsapp,
  }) async {
    final currentProfile = _ref.read(authNotifierProvider).profile;
    if (currentProfile == null) return false;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final updated = await _repository.updateProfile(
        id: currentProfile.id,
        fullName: fullName,
        username: username,
        phone: phone,
        bio: bio,
        whatsapp: whatsapp,
      );
      _ref.read(authNotifierProvider.notifier).updateCurrentProfile(updated);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'تم تحديث الملف الشخصي بنجاح',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<String?> uploadAvatar({
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    final currentProfile = _ref.read(authNotifierProvider).profile;
    if (currentProfile == null) return null;

    state = state.copyWith(
      isUploadingAvatar: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      final avatarUrl = await _repository.uploadAvatar(
        userId: currentProfile.id,
        imageBytes: bytes,
        fileExtension: fileExtension,
      );

      final updated = await _repository.updateProfile(
        id: currentProfile.id,
        fullName: currentProfile.fullName,
        username: currentProfile.username,
        avatarUrl: avatarUrl,
      );
      _ref.read(authNotifierProvider.notifier).updateCurrentProfile(updated);
      state = state.copyWith(
        isUploadingAvatar: false,
        successMessage: 'تم تحديث الصورة الشخصية بنجاح',
      );
      return avatarUrl;
    } catch (e) {
      state = state.copyWith(
        isUploadingAvatar: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  Future<bool> changePassword(String newPassword) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    );
    try {
      await _repository.changePassword(newPassword: newPassword);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'تم تغيير كلمة السر بنجاح',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}

final profileNotifierProvider =
    StateNotifierProvider.autoDispose<ProfileNotifier, ProfileState>((ref) {
      final repo = ref.watch(profileRepositoryProvider);
      return ProfileNotifier(ref, repo);
    });
