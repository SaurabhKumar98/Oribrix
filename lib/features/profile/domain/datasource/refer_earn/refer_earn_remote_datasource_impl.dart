import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/refer_earn/refer_earn_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

class ReferEarnRemoteDatasourceImpl implements ReferEarnRemoteDatasource {
  final ApiClient apiClient;

  ReferEarnRemoteDatasourceImpl(this.apiClient);

  @override
  Future<ReferralResponseModel> getReferEarnData() async {
    return apiClient.get(
      url: ApiConstants.referAndEarn,
      parser: ReferralResponseModel.fromJson,
    );
  }
}
