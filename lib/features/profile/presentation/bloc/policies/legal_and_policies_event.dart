import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';

abstract class LegalAndPoliciesEvent extends Equatable {
  const LegalAndPoliciesEvent();

  @override
  List<Object?> get props => [];
}

class FetchLegalAndPolicies extends LegalAndPoliciesEvent {
  final LegalPolicyType type;

  const FetchLegalAndPolicies({required this.type});

  @override
  List<Object?> get props => [type];
}
