import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:whatsapp_clone/features/auth/repository/auth_repository.dart';
import 'package:whatsapp_clone/models/user.dart';

class AuthState {
  final bool isLoading;
  final bool isSuccess;
  final String error;

  AuthState({
    required this.isLoading,
    required this.isSuccess,
    required this.error,
  });

  AuthState copyWith({bool? isLoading, bool? isSuccess, String? error}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error ?? this.error,
    );
  }

  AuthState.initial() : isLoading = false, isSuccess = false, error = '';
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository repository;

  AuthNotifier({required this.repository}) : super(AuthState.initial());

  Future<void> sendOtp({
    required String phoneNumber,
    required Function(PhoneAuthCredential credential) verificationCompleted,
    required Function(FirebaseAuthException error) verificationFailed,
    required Function(String verificationId) codeSent,
  }) async {
    state = state.copyWith(isLoading: true, isSuccess: false, error: '');
    try {
      await repository.sendOtp(
        phoneNumber: phoneNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: (error) {
          state = state.copyWith(isLoading: false, isSuccess: false, error: '');
          verificationFailed(error);
        },
        codeSent: (verificationId) {
          state = state.copyWith(isLoading: false, isSuccess: true, error: '');
          codeSent(verificationId);
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: e.toString(),
      );
    }
  }

  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
    required Function(User user) onSuccess,
    required Function(FirebaseAuthException error) onError,
  }) async {
    state = state.copyWith(isLoading: true, isSuccess: false, error: '');
    await repository.verifyOtp(
      verificationId: verificationId,
      smsCode: smsCode,
      onSuccess: (user) {
        state = state.copyWith(isLoading: false, isSuccess: true, error: '');
        onSuccess(user);
      },
      onError: (error) {
        state = state.copyWith(
          isLoading: false,
          isSuccess: false,
          error: error.message ?? 'Unknown error',
        );
        onError(error);
      },
    );
  }

  Future<void> saveUserData({
    required String name,
    required File? profilePic,
  }) async {
    state = state.copyWith(isLoading: true, isSuccess: false, error: '');
    try {
      await repository.saveUserData(name: name, profilePic: profilePic);
      state = state.copyWith(isLoading: false, isSuccess: true, error: '');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: e.toString(),
      );
    }
  }

  Future<UserModel?> getCurrentUser() async {
    UserModel? user = await repository.getCurrentUser();
    return user;
  }

  Future<UserModel?> getReceiverUser({required String receiverId}) async {
    UserModel? user = await repository.getReceiverUser(receiverId: receiverId);
    return user;
  }

  void setOnlineStatus(bool isOnline) {
    repository.setOnlineStatus(isOnline);
  }
}

final authControllerProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final repository = ref.read(authRepositoryProvider);
  return AuthNotifier(repository: repository);
});

final currentUserProvider = FutureProvider((ref) {
  final authController = ref.watch(authControllerProvider.notifier);
  return authController.getCurrentUser();
});

final receiverUserProvider = FutureProvider.family((ref, receiverId) {
  final authController = ref.watch(authControllerProvider.notifier);
  return authController.getReceiverUser(receiverId: receiverId.toString());
});
