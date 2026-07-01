import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_request_model.dart';

abstract class ReturnClaimRemoteDatasource {
  Future<List<ReturnClaimOrderModel>> getOrders();

  Future<void> submitClaim(ReturnClaimRequestModel request);
}
