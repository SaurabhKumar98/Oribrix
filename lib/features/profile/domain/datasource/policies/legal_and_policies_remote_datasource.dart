import 'package:housizy/features/profile/domain/models/policies/legal_policies_response_model.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';

abstract class LegalAndPoliciesRemoteDatasource {
  Future<LegalAndPoliciesResponseModel> getLegalAndPolicies({
    required LegalPolicyType type,
  });
}
