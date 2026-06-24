import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  final bool navigateToAuth;

  const OnboardingState({
    this.navigateToAuth = false,
  });

  OnboardingState copyWith({
    bool? navigateToAuth,
  }) {
    return OnboardingState(
      navigateToAuth:
          navigateToAuth ??
          this.navigateToAuth,
    );
  }

  @override
  List<Object?> get props => [
        navigateToAuth,
      ];
}