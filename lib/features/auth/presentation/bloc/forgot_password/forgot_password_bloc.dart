import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/utils/app_validator.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_event.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';

class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final AuthRepository repository;

  ForgotPasswordBloc(this.repository) : super(const ForgotPasswordState()) {
    on<ForgotPasswordIdentifierChanged>(_onIdentifierChanged);

    on<ForgotPasswordSendOtpPressed>(_onSendOtpPressed);

    on<ForgotPasswordOtpChanged>(_onOtpChanged);

    on<ForgotPasswordVerifyOtpPressed>(_onVerifyOtpPressed);

    on<ForgotPasswordNewPasswordChanged>(_onNewPasswordChanged);

    on<ForgotPasswordConfirmPasswordChanged>(_onConfirmPasswordChanged);

    on<ForgotPasswordUpdatePasswordPressed>(_onUpdatePasswordPressed);

    on<ForgotPasswordReset>(_onReset);
  }

  void _onIdentifierChanged(
    ForgotPasswordIdentifierChanged event,
    Emitter<ForgotPasswordState> emit,
  ) {
    final value = event.value.trim();

    emit(
      state.copyWith(
        identifier: value,
        identifierError: null,
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> _onSendOtpPressed(
    ForgotPasswordSendOtpPressed event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final identifier = state.identifier.trim();

    final error = AppValidator.validateIdentifier(identifier);

    if (error != null) {
      emit(state.copyWith(identifierError: error));

      return;
    }

    emit(
      state.copyWith(loading: true, clearErrors: true, clearErrorMessage: true),
    );

    try {
      final response = await repository.sendForgotPasswordOtp(
        identifier: identifier,
      );

      emit(
        state.copyWith(
          loading: false,
          otpSent: response.success,
          otp: '',
          clearErrors: true,
          clearErrorMessage: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  void _onOtpChanged(
    ForgotPasswordOtpChanged event,
    Emitter<ForgotPasswordState> emit,
  ) {
    emit(
      state.copyWith(otp: event.otp, otpError: null, clearErrorMessage: true),
    );
  }

  Future<void> _onVerifyOtpPressed(
    ForgotPasswordVerifyOtpPressed event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final otp = state.otp.trim();
    final otpError = AppValidator.otp(state.otp);

    if (otpError != null) {
      emit(state.copyWith(otpError: otpError));
      return;
    }
    emit(
      state.copyWith(loading: true, clearErrors: true, clearErrorMessage: true),
    );

    try {
      final response = await repository.verifyForgotPasswordOtp(
        identifier: state.identifier,
        otp: otp,
      );

      emit(
        state.copyWith(
          loading: false,
          otpVerified: response.success,
          clearErrors: true,
          resetToken: response.data?.resetToken ?? '',
          clearErrorMessage: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  void _onNewPasswordChanged(
    ForgotPasswordNewPasswordChanged event,
    Emitter<ForgotPasswordState> emit,
  ) {
    emit(
      state.copyWith(
        newPassword: event.password,
        newPasswordError: null,
        confirmPasswordError: null,
        clearErrorMessage: true,
      ),
    );
  }

  void _onConfirmPasswordChanged(
    ForgotPasswordConfirmPasswordChanged event,
    Emitter<ForgotPasswordState> emit,
  ) {
    emit(
      state.copyWith(
        confirmPassword: event.password,
        confirmPasswordError: null,
        clearErrorMessage: true,
      ),
    );
  }

  Future<void> _onUpdatePasswordPressed(
    ForgotPasswordUpdatePasswordPressed event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final newPassword = state.newPassword;
    final confirmPassword = state.confirmPassword;

    final passwordError = AppValidator.password(newPassword);

    final confirmError = AppValidator.confirmPassword(
      confirmPassword,
      newPassword,
    );

    if (passwordError != null || confirmError != null) {
      emit(
        state.copyWith(
          newPasswordError: passwordError,
          confirmPasswordError: confirmError,
        ),
      );
      return;
    }
    if (passwordError != null || confirmError != null) {
      emit(
        state.copyWith(
          newPasswordError: passwordError,
          confirmPasswordError: confirmError,
        ),
      );

      return;
    }

    emit(
      state.copyWith(loading: true, clearErrors: true, clearErrorMessage: true),
    );

    final body = {
      "identifier": state.identifier,
      "newPassword": state.newPassword,
      "confirmPassword": state.confirmPassword,
      "resetToken": state.resetToken,
    };

    try {
      final response = await repository.updateNewPassword(body: body);

      emit(
        state.copyWith(
          loading: false,
          clearErrors: true,
          clearErrorMessage: true,
          isUpdatedPassword: response.success,
          successMessage: response.message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  void _onReset(ForgotPasswordReset event, Emitter<ForgotPasswordState> emit) {
    emit(const ForgotPasswordState());
  }
}
