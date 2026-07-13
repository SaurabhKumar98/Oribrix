import 'package:equatable/equatable.dart';

abstract class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object?> get props => [];
}

class OtpChanged extends OtpEvent {
  final String otp;

  const OtpChanged(this.otp);

  @override
  List<Object?> get props => [otp];
}

class OtpSubmitted extends OtpEvent {
  final String identifier;

  const OtpSubmitted({required this.identifier});

  @override
  List<Object?> get props => [identifier];
}

class OtpTimerTicked extends OtpEvent {
  const OtpTimerTicked();
}

class OtpResendRequested extends OtpEvent {
  final String identifier;

  const OtpResendRequested({required this.identifier});

  @override
  List<Object?> get props => [identifier];
}

class OtpMessagesCleared extends OtpEvent {
  const OtpMessagesCleared();
}
