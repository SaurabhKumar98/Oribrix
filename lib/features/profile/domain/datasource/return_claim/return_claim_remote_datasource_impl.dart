import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';

class ReturnClaimRemoteDatasourceImpl implements ReturnClaimRemoteDatasource {
  final ApiClient apiClient;
  ReturnClaimRemoteDatasourceImpl(this.apiClient);
  @override
  Future<List<ReturnClaimOrderModel>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const [
      ReturnClaimOrderModel(
        orderId: 'ORD-2841',
        title: 'UltraTech PPC 200 bags',
        subtitle: 'Delivered today · Site B-12',
      ),
    ];
  }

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
