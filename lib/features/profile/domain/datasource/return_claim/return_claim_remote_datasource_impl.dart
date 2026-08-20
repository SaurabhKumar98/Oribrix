import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';

class ReturnClaimRemoteDatasourceImpl implements ReturnClaimRemoteDatasource {
  final ApiClient apiClient;
  ReturnClaimRemoteDatasourceImpl(this.apiClient);

  @override
  Future<void> submitClaim({required String orderId, required FormData data}) {
    final url = "${ApiConstants.orders}/$orderId/return";

    return apiClient.postVoid(url: url, data: data);
  }

  @override
  Future<ReturnHistoryResponseModel> getReturnHistory() {
    return apiClient.get(
      url: ApiConstants.returnHistory,
      parser: ReturnHistoryResponseModel.fromJson,
    );
  }
}
