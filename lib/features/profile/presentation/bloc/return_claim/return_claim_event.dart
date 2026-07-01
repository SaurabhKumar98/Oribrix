import 'package:equatable/equatable.dart';

abstract class ReturnClaimEvent extends Equatable {
  const ReturnClaimEvent();

  @override
  List<Object?> get props => [];
}

class ReturnClaimInitialLoaded extends ReturnClaimEvent {
  const ReturnClaimInitialLoaded();
}

class ClaimTypeChanged extends ReturnClaimEvent {
  final String claimType;

  const ClaimTypeChanged(this.claimType);

  @override
  List<Object?> get props => [claimType];
}

class DescriptionChanged extends ReturnClaimEvent {
  final String description;

  const DescriptionChanged(this.description);

  @override
  List<Object?> get props => [description];
}

class SubmitClaimPressed extends ReturnClaimEvent {
  const SubmitClaimPressed();
}
