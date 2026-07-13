import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_request_model.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';

class ReturnClaimRepositoryImpl implements ReturnClaimRepository {
  final ReturnClaimRemoteDatasource datasource;

  ReturnClaimRepositoryImpl(this.datasource);

  @override
  Future<List<ReturnClaimOrderModel>> getOrders() {
    return datasource.getOrders();
  }

  @override
  Future<void> submitClaim(ReturnClaimRequestModel request) {
    return datasource.submitClaim(request);
  }
}
