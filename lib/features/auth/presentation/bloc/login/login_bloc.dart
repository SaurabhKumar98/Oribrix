import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_otp_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/login_with_password_request_model.dart';
import 'package:housizy/features/auth/domain/models/login/send_login_otp_request_model.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_event.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository authRepository;

  LoginBloc(this.authRepository) : super(const LoginState()) {
    on<LoginIdentifierChanged>(_onIdentifierChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginOtpChanged>(_onOtpChanged);
    on<LoginSubmitted>(_onPasswordLogin);
    on<LoginWithOtpSubmitted>(_onRequestOtp);
    on<VerifyLoginOtpSubmitted>(_onVerifyOtp);
    on<LoginMessagesCleared>(_onMessagesCleared);
  }

  void _onIdentifierChanged(
    LoginIdentifierChanged event,
    Emitter<LoginState> emit,
  ) {
    final identifier = event.identifier.trim();

    emit(
      state.copyWith(
        identifier: identifier,
        isValidIdentifier: identifier.isNotEmpty,

        otp: '',
        isValidOtp: false,
        isOtpSent: false,

        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        password: event.password,
        isValidPassword: event.password.length >= 6,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  void _onOtpChanged(LoginOtpChanged event, Emitter<LoginState> emit) {
    final otp = event.otp.replaceAll(RegExp(r'[^0-9]'), '');

    emit(
      state.copyWith(
        otp: otp,
        isValidOtp: otp.length == 6,
        clearError: true,
        clearSuccess: true,
      ),
    );
  }

  Future<void> _onPasswordLogin(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.isLoading) return;

    if (!state.isValidIdentifier) {
      emit(
        state.copyWith(errorMessage: 'Please enter email or mobile number.'),
      );
      return;
    }

    if (!state.isValidPassword) {
      emit(state.copyWith(errorMessage: 'Please enter a valid password.'));
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final fcmToken = AppPreferences.getFCMToken();

      final result = await authRepository.loginWithPassword(
        request: LoginWithPasswordRequestModel(
          identifier: state.identifier,
          password: state.password,
          fcmToken: fcmToken ?? "",
        ),
      );

      if (result.success) {
        final response = result.data!;

        await AppPreferences.saveSession(
          accessToken: response.accessToken ?? '',
          refreshToken: response.refreshToken ?? '',
          userId: response.user?.id ?? '',
        );
        if (!state.identifier.contains("@")) {
          debugPrint("User Mobile:${state.identifier}");
          await AppPreferences.saveUserMobile(state.identifier);
        }

        emit(
          state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            successMessage: response.message,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst("Exception: ", ""),
        ),
      );
    }
  }

  Future<void> _onRequestOtp(
    LoginWithOtpSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.isLoading) return;

    if (!state.isValidIdentifier) {
      emit(
        state.copyWith(errorMessage: 'Please enter email or mobile number.'),
      );
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final result = await authRepository.sendLoginOtp(
        request: SendLoginOtpRequestModel(identifier: state.identifier),
      );

      if (result.success) {
        emit(
          state.copyWith(
            isLoading: false,
            isOtpSent: true,
            successMessage: result.message,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst("Exception: ", ""),
        ),
      );
    }
  }

  Future<void> _onVerifyOtp(
    VerifyLoginOtpSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.isLoading) return;

    if (!state.isValidOtp) {
      emit(state.copyWith(errorMessage: 'Please enter a valid OTP.'));
      return;
    }

    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    try {
      final fcmToken = AppPreferences.getFCMToken();

      final result = await authRepository.loginWithOtp(
        request: LoginWithOtpRequestModel(
          identifier: state.identifier,
          otp: state.otp,
          fcmToken: fcmToken ?? "",
        ),
      );

      if (result.success) {
        final response = result.data!;

        await AppPreferences.saveSession(
          accessToken: response.accessToken ?? '',
          refreshToken: response.refreshToken ?? '',
          userId: response.user?.id ?? '',
        );

        if (!state.identifier.contains("@")) {
          debugPrint("User Mobile:${state.identifier}");
          await AppPreferences.saveUserMobile(state.identifier);
        }

        emit(
          state.copyWith(
            isLoading: false,
            isAuthenticated: true,
            successMessage: response.message,
          ),
        );
      } else {
        emit(state.copyWith(isLoading: false, errorMessage: result.message));
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: e.toString().replaceFirst("Exception: ", ""),
        ),
      );
    }
  }

  void _onMessagesCleared(
    LoginMessagesCleared event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }
}
