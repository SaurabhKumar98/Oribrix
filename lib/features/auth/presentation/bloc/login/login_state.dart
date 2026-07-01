import 'package:equatable/equatable.dart';

class LoginState extends Equatable {
  final String phone;

  final String password;

  final bool isValidPhone;

  final bool isValidPassword;

  final bool isLoading;

  final bool isAuthenticated;

  final String? errorMessage;

  final String? successMessage;

  const LoginState({
    this.phone = '',
    this.password = '',
    this.isValidPhone = false,
    this.isValidPassword = false,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get canLogin =>
      isValidPhone &&
      isValidPassword &&
      !isLoading;

  LoginState copyWith({
    String? phone,
    String? password,
    bool? isValidPhone,
    bool? isValidPassword,
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return LoginState(
      phone: phone ?? this.phone,
      password:
          password ?? this.password,
      isValidPhone:
          isValidPhone ??
          this.isValidPhone,
      isValidPassword:
          isValidPassword ??
          this.isValidPassword,
      isLoading:
          isLoading ?? this.isLoading,
      isAuthenticated:
          isAuthenticated ??
          this.isAuthenticated,
      errorMessage: clearError
          ? null
          : errorMessage ??
                this.errorMessage,
      successMessage:
          clearSuccess
          ? null
          : successMessage ??
                this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
        phone,
        password,
        isValidPhone,
        isValidPassword,
        isLoading,
        isAuthenticated,
        errorMessage,
        successMessage,
      ];
}