import 'package:equatable/equatable.dart';

class ForgotPasswordState extends Equatable {
  final String identifier;
  final String otp;
  final String newPassword;
  final String confirmPassword;
  final String resetToken;
  final bool otpSent;
  final bool otpVerified;

  final bool isUpdatedPassword;
  final String? successMessage;

  final bool loading;

  final String? identifierError;
  final String? otpError;
  final String? newPasswordError;
  final String? confirmPasswordError;

  final String? errorMessage;

  const ForgotPasswordState({
    this.identifier = '',
    this.otp = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.resetToken = '',
    this.otpSent = false,
    this.otpVerified = false,
    this.isUpdatedPassword = false,
    this.successMessage,
    this.loading = false,
    this.identifierError,
    this.otpError,
    this.newPasswordError,
    this.confirmPasswordError,
    this.errorMessage,
  });

  ForgotPasswordState copyWith({
    String? identifier,
    String? otp,
    String? newPassword,
    String? confirmPassword,
    String? resetToken,
    bool? otpSent,
    bool? otpVerified,
    bool? isUpdatedPassword,
    String? successMessage,
    bool? loading,
    String? identifierError,
    String? otpError,
    String? newPasswordError,
    String? confirmPasswordError,
    String? errorMessage,
    bool clearErrors = false,
    bool clearErrorMessage = false,
  }) {
    return ForgotPasswordState(
      identifier: identifier ?? this.identifier,
      otp: otp ?? this.otp,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      resetToken: resetToken ?? this.resetToken,
      otpSent: otpSent ?? this.otpSent,
      otpVerified: otpVerified ?? this.otpVerified,
      isUpdatedPassword: isUpdatedPassword ?? this.isUpdatedPassword,
      successMessage: successMessage ?? this.successMessage,
      loading: loading ?? this.loading,

      identifierError: clearErrors
          ? null
          : identifierError ?? this.identifierError,

      otpError: clearErrors ? null : otpError ?? this.otpError,

      newPasswordError: clearErrors
          ? null
          : newPasswordError ?? this.newPasswordError,

      confirmPasswordError: clearErrors
          ? null
          : confirmPasswordError ?? this.confirmPasswordError,

      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    identifier,
    otp,
    newPassword,
    confirmPassword,
    resetToken,
    otpSent,
    otpVerified,
    isUpdatedPassword,
    successMessage,
    loading,
    identifierError,
    otpError,
    newPasswordError,
    confirmPasswordError,
    errorMessage,
  ];
}
