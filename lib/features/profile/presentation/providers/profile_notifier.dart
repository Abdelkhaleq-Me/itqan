import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:itqan/core/errors/network_exceptions.dart';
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
        phone: phone,
        bio: bio,
        whatsapp: whatsapp,
      );
      if (!mounted) return true;
      _ref.read(authNotifierProvider.notifier).updateCurrentProfile(updated);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'تم تحديث الملف الشخصي بنجاح',
      );
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isLoading: false,
        errorMessage: NetworkErrorMapper.toArabicMessage(e),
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
      if (!mounted) return avatarUrl;

      final updated = await _repository.updateProfile(
        id: currentProfile.id,
        fullName: currentProfile.fullName,
        phone: currentProfile.phone,
        bio: currentProfile.bio,
        whatsapp: currentProfile.whatsapp,
        avatarUrl: avatarUrl,
      );
      if (!mounted) return avatarUrl;
      _ref.read(authNotifierProvider.notifier).updateCurrentProfile(updated);
      state = state.copyWith(
        isUploadingAvatar: false,
        successMessage: 'تم تحديث الصورة الشخصية بنجاح',
      );
      return avatarUrl;
    } catch (e) {
      if (!mounted) return null;
      state = state.copyWith(
        isUploadingAvatar: false,
        errorMessage: NetworkErrorMapper.toArabicMessage(e),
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
      if (!mounted) return true;
      final currentProfile = _ref.read(authNotifierProvider).profile;
      if (currentProfile != null && currentProfile.mustChangePassword) {
        _ref
            .read(authNotifierProvider.notifier)
            .updateCurrentProfile(
              currentProfile.copyWith(mustChangePassword: false),
            );
      }
      state = state.copyWith(
        isLoading: false,
        successMessage: 'تم تغيير كلمة السر بنجاح',
      );
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isLoading: false,
        errorMessage: NetworkErrorMapper.toArabicMessage(e),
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
