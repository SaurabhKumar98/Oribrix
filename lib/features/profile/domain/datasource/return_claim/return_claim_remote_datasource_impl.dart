import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_claim_request_model.dart';

class ReturnClaimRemoteDatasourceImpl implements ReturnClaimRemoteDatasource {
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
  Future<void> submitClaim(ReturnClaimRequestModel request) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
