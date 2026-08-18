import 'package:dio/dio.dart';
import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';

class ReturnClaimRepositoryImpl implements ReturnClaimRepository {
  final ReturnClaimRemoteDatasource datasource;

  ReturnClaimRepositoryImpl(this.datasource);

  @override
  Future<List<ReturnClaimOrderModel>> getOrders() {
    return datasource.getOrders();
  }

  @override
  Future<void> submitClaim({required String orderId, required FormData data}) {
    return datasource.submitClaim(orderId: orderId, data: data);
  }

  @override
  Future<ReturnHistoryResponseModel> getReturnHistory() {
    return datasource.getReturnHistory();
  }
}
