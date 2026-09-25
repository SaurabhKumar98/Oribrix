import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/auth/domain/models/login/login_response_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_request_model.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this.authRepository}) : super(const LoginState()) {
    on<LoginIdentifierChanged>(_onIdentifierChanged);
    on<LoginAuthModeChanged>(_onAuthModeChanged);
    on<LoginOtpChanged>(_onOtpChanged);
    on<LoginWithOtpSubmitted>(_onRequestOtp);
    on<VerifyLoginOtpSubmitted>(_onVerifyOtp);
    on<LoginMessagesCleared>(_onMessagesCleared);
  }

  final AuthRepository authRepository;

  bool _isValidMobile(String value) {
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(value);
  }

  bool _isValidEmail(String value) {
    return RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?)+$',
    ).hasMatch(value);
  }

  void _onAuthModeChanged(
    LoginAuthModeChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        identifier: '',
        otp: '',
        isPhoneLogin: event.isPhone,
        isValidIdentifier: false,
        isValidOtp: false,
        isOtpSent: false,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );
  }

  void _onIdentifierChanged(
    LoginIdentifierChanged event,
    Emitter<LoginState> emit,
  ) {
    final identifier = event.identifier.trim();

    final isValid = state.isPhoneLogin
        ? _isValidMobile(identifier)
        : _isValidEmail(identifier);

    emit(
      state.copyWith(
        identifier: event.identifier,
        isValidIdentifier: isValid,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );
  }

  void _onOtpChanged(LoginOtpChanged event, Emitter<LoginState> emit) {
    final otp = event.otp.trim();

    emit(
      state.copyWith(
        otp: otp,
        isValidOtp: RegExp(r'^[0-9]{6}$').hasMatch(otp),
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> _onRequestOtp(
    LoginWithOtpSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.isValidIdentifier || state.isLoading) {
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      final response = await authRepository.sendLoginOtp(
        request: SendLoginOtpRequestModel(identifier: state.identifier.trim()),
      );

      emit(
        state.copyWith(
          isLoading: false,
          isOtpSent: true,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onVerifyOtp(
    VerifyLoginOtpSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (!state.canVerifyOtp) {
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        clearErrorMessage: true,
        clearSuccessMessage: true,
      ),
    );

    try {
      final fcmToken = AppPreferences.getFCMToken();

      final LoginResponseModel response = await authRepository.loginWithOtp(
        request: LoginWithOtpRequestModel(
          identifier: state.identifier.trim(),
          otp: state.otp.trim(),
          fcmToken: fcmToken ?? '',
        ),
      );

      if (response.success) {
        await AppPreferences.saveSession(
          accessToken: response.accessToken ?? '',
          refreshToken: response.refreshToken ?? '',
          userId: response.userId ?? '',
        );

        if (!state.identifier.contains('@')) {
          debugPrint('User Mobile: ${state.identifier}');
          await AppPreferences.saveUserMobile(state.identifier);
        }
      }

      emit(
        state.copyWith(
          isLoading: false,
          isAuthenticated: response.success,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onMessagesCleared(
    LoginMessagesCleared event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(clearErrorMessage: true, clearSuccessMessage: true));
  }
}
