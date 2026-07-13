import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginIdentifierChanged extends LoginEvent {
  final String identifier;

  const LoginIdentifierChanged(this.identifier);

  @override
  List<Object?> get props => [identifier];
}

class LoginPasswordChanged extends LoginEvent {
  final String password;

  const LoginPasswordChanged(this.password);

  @override
  List<Object?> get props => [password];
}

class LoginOtpChanged extends LoginEvent {
  final String otp;

  const LoginOtpChanged(this.otp);

  @override
  List<Object?> get props => [otp];
}

class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}

class LoginWithOtpSubmitted extends LoginEvent {
  const LoginWithOtpSubmitted();
}

class VerifyLoginOtpSubmitted extends LoginEvent {
  const VerifyLoginOtpSubmitted();
}

class LoginMessagesCleared extends LoginEvent {
  const LoginMessagesCleared();
}
