import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policies_response_model.dart';

class LegalAndPoliciesState extends Equatable {
  final bool isLoading;

  final LegalAndPoliciesData? policyData;

  final String? errorMessage;

  const LegalAndPoliciesState({
    this.isLoading = false,
    this.policyData,
    this.errorMessage,
  });

  LegalAndPoliciesState copyWith({
    bool? isLoading,
    LegalAndPoliciesData? policyData,
    String? errorMessage,
    bool clearPolicyData = false,
    bool clearError = false,
  }) {
    return LegalAndPoliciesState(
      isLoading: isLoading ?? this.isLoading,
      policyData: clearPolicyData ? null : policyData ?? this.policyData,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, policyData, errorMessage];
}
