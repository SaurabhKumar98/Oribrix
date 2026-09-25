abstract class LoginEvent {
  const LoginEvent();
}

class LoginIdentifierChanged extends LoginEvent {
  const LoginIdentifierChanged(this.identifier);

  final String identifier;
}

class LoginAuthModeChanged extends LoginEvent {
  const LoginAuthModeChanged({required this.isPhone});

  final bool isPhone;
}

class LoginOtpChanged extends LoginEvent {
  const LoginOtpChanged(this.otp);

  final String otp;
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
