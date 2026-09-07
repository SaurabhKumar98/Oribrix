import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/policies/legal_and_policies_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policies_response_model.dart';
import 'package:housizy/features/profile/domain/models/policies/legal_policy_type.dart';

class LegalAndPoliciesRemoteDatasourceImpl
    extends LegalAndPoliciesRemoteDatasource {
  final ApiClient apiClient;
  LegalAndPoliciesRemoteDatasourceImpl(this.apiClient);
  @override
  Future<LegalAndPoliciesResponseModel> getLegalAndPolicies({
    required LegalPolicyType type,
  }) async {
    return apiClient.get(
      url: type.endpoint,
      parser: LegalAndPoliciesResponseModel.fromJson,
    );
  }
}
