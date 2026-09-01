import 'package:housizy/features/profile/domain/datasource/policies/legal_and_policies_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policies_response_model.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository.dart';

class LegalAndPoliciesRepositoryImpl extends LegalAndPoliciesRepository {
  final LegalAndPoliciesRemoteDatasource remoteDatasource;

  LegalAndPoliciesRepositoryImpl(this.remoteDatasource);

  @override
  Future<LegalAndPoliciesResponseModel> getLegalAndPolicies({
    required LegalPolicyType type,
  }) {
    return remoteDatasource.getLegalAndPolicies(type: type);
  }
}
