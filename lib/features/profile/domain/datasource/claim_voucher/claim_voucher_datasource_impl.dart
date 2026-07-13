import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_coupon_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_request_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_response_model.dart';

class ClaimVoucherDatasourceImpl implements ClaimVoucherDatasource {
  ClaimVoucherDatasourceImpl();

  @override
  Future<ClaimVoucherResponseModel> claimVoucher({
    required ClaimVoucherRequestModel request,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ApprovedCouponResponseModel> getApprovedCoupons() async {
    throw UnimplementedError();
  }
}
