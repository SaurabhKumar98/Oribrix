import 'package:housizy/features/profile/domain/models/claim_voucher/approved_coupon_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_request_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_response_model.dart';

abstract class ClaimVoucherDatasource {
  Future<ClaimVoucherResponseModel> claimVoucher({
    required ClaimVoucherRequestModel request,
  });

  Future<ApprovedCouponResponseModel> getApprovedCoupons();
}
