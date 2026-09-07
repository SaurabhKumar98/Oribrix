import 'package:equatable/equatable.dart';

abstract class ForgotPasswordEvent extends Equatable {
  const ForgotPasswordEvent();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordIdentifierChanged extends ForgotPasswordEvent {
  final String value;

  const ForgotPasswordIdentifierChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class ForgotPasswordSendOtpPressed extends ForgotPasswordEvent {
  const ForgotPasswordSendOtpPressed();
}

class ForgotPasswordOtpChanged extends ForgotPasswordEvent {
  final String otp;

  const ForgotPasswordOtpChanged(this.otp);

  @override
  List<Object?> get props => [otp];
}

class ForgotPasswordVerifyOtpPressed extends ForgotPasswordEvent {
  const ForgotPasswordVerifyOtpPressed();
}

class ForgotPasswordNewPasswordChanged extends ForgotPasswordEvent {
  final String password;

  const ForgotPasswordNewPasswordChanged(this.password);

  @override
  List<Object?> get props => [password];
}

class ForgotPasswordConfirmPasswordChanged extends ForgotPasswordEvent {
  final String password;

  const ForgotPasswordConfirmPasswordChanged(this.password);

  @override
  List<Object?> get props => [password];
}

class ForgotPasswordUpdatePasswordPressed extends ForgotPasswordEvent {
  const ForgotPasswordUpdatePasswordPressed();
}

class ForgotPasswordReset extends ForgotPasswordEvent {
  const ForgotPasswordReset();
}
