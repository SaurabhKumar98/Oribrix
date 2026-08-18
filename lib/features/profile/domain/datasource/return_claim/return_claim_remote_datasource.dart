import 'package:dio/dio.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';

abstract class ReturnClaimRemoteDatasource {
  Future<List<ReturnClaimOrderModel>> getOrders();

  Future<void> submitClaim({required String orderId, required FormData data});

  Future<ReturnHistoryResponseModel> getReturnHistory();
}
