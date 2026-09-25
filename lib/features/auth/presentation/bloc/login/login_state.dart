import 'package:equatable/equatable.dart';

class LoginState extends Equatable {
  const LoginState({
    this.identifier = '',
    this.otp = '',
    this.isPhoneLogin = true,
    this.isValidIdentifier = false,
    this.isValidOtp = false,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.isOtpSent = false,
    this.errorMessage,
    this.successMessage,
  });

  final String identifier;
  final String otp;

  final bool isPhoneLogin;

  final bool isValidIdentifier;
  final bool isValidOtp;

  final bool isLoading;
  final bool isAuthenticated;
  final bool isOtpSent;

  final String? errorMessage;
  final String? successMessage;

  bool get canRequestOtp => isValidIdentifier && !isLoading && !isOtpSent;

  bool get canVerifyOtp =>
      isValidIdentifier && isValidOtp && !isLoading && isOtpSent;

  String? get identifierError {
    if (identifier.trim().isEmpty) {
      return null;
    }

    if (isPhoneLogin) {
      if (!_isValidMobile(identifier.trim())) {
        return 'Enter a valid mobile number';
      }
    } else {
      if (!_isValidEmail(identifier.trim())) {
        return 'Enter a valid email address';
      }
    }

    return null;
  }

  static bool _isValidMobile(String value) {
    return RegExp(r'^[6-9][0-9]{9}$').hasMatch(value);
  }

  static bool _isValidEmail(String value) {
    return RegExp(
      r'^[a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+@'
      r'[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?'
      r'(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}'
      r'[a-zA-Z0-9])?)+$',
    ).hasMatch(value);
  }

  LoginState copyWith({
    String? identifier,
    String? otp,
    bool? isPhoneLogin,
    bool? isValidIdentifier,
    bool? isValidOtp,
    bool? isLoading,
    bool? isAuthenticated,
    bool? isOtpSent,
    String? errorMessage,
    String? successMessage,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
  }) {
    return LoginState(
      identifier: identifier ?? this.identifier,
      otp: otp ?? this.otp,
      isPhoneLogin: isPhoneLogin ?? this.isPhoneLogin,
      isValidIdentifier: isValidIdentifier ?? this.isValidIdentifier,
      isValidOtp: isValidOtp ?? this.isValidOtp,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      successMessage: clearSuccessMessage
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    identifier,
    otp,
    isPhoneLogin,
    isValidIdentifier,
    isValidOtp,
    isLoading,
    isAuthenticated,
    isOtpSent,
    errorMessage,
    successMessage,
  ];
}
