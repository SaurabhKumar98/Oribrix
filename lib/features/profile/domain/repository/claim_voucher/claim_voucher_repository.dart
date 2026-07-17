import 'dart:io';

import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/request_claim_response_model.dart';

abstract class ClaimVoucherRepository {
  Future<Result<RequestClaimResponseModel>> requestClaim({required File image});

  Future<Result<ApprovedVouchersResponseModel>> getApprovedVouchers();
}
