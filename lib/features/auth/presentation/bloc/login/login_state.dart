import 'package:equatable/equatable.dart';

class LoginState extends Equatable {
  final String identifier;
  final String password;
  final String otp;

  final bool isValidIdentifier;
  final bool isValidPassword;
  final bool isValidOtp;

  final bool isLoading;

  /// Password login success
  final bool isAuthenticated;

  /// OTP request success
  final bool isOtpSent;

  final String? errorMessage;
  final String? successMessage;

  const LoginState({
    this.identifier = '',
    this.password = '',
    this.otp = '',
    this.isValidIdentifier = false,
    this.isValidPassword = false,
    this.isValidOtp = false,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.isOtpSent = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get canLogin => isValidIdentifier && isValidPassword && !isLoading;

  bool get canRequestOtp => isValidIdentifier && !isLoading;

  bool get canVerifyOtp => isValidIdentifier && isValidOtp && !isLoading;

  LoginState copyWith({
    String? identifier,
    String? password,
    String? otp,

    bool? isValidIdentifier,
    bool? isValidPassword,
    bool? isValidOtp,

    bool? isLoading,
    bool? isAuthenticated,
    bool? isOtpSent,

    String? errorMessage,
    String? successMessage,

    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return LoginState(
      identifier: identifier ?? this.identifier,
      password: password ?? this.password,
      otp: otp ?? this.otp,

      isValidIdentifier: isValidIdentifier ?? this.isValidIdentifier,

      isValidPassword: isValidPassword ?? this.isValidPassword,

      isValidOtp: isValidOtp ?? this.isValidOtp,

      isLoading: isLoading ?? this.isLoading,

      isAuthenticated: isAuthenticated ?? this.isAuthenticated,

      isOtpSent: isOtpSent ?? this.isOtpSent,

      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,

      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    identifier,
    password,
    otp,
    isValidIdentifier,
    isValidPassword,
    isValidOtp,
    isLoading,
    isAuthenticated,
    isOtpSent,
    errorMessage,
    successMessage,
  ];
}
