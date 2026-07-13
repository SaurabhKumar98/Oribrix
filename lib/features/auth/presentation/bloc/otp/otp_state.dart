import 'package:equatable/equatable.dart';

class OtpState extends Equatable {
  final String otp;

  final bool isLoading;

  final bool isVerified;

  final int secondsRemaining;

  final String? errorMessage;

  final String? successMessage;

  const OtpState({
    this.otp = '',
    this.isLoading = false,
    this.isVerified = false,
    this.secondsRemaining = 24,
    this.errorMessage,
    this.successMessage,
  });

  bool get isValidOtp => otp.trim().length == 6;

  bool get canResendOtp => secondsRemaining == 0;

  OtpState copyWith({
    String? otp,
    bool? isLoading,
    bool? isVerified,
    int? secondsRemaining,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return OtpState(
      otp: otp ?? this.otp,

      isLoading: isLoading ?? this.isLoading,

      isVerified: isVerified ?? this.isVerified,

      secondsRemaining: secondsRemaining ?? this.secondsRemaining,

      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,

      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
    otp,
    isLoading,
    isVerified,
    secondsRemaining,
    errorMessage,
    successMessage,
  ];
}
