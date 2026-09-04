import 'dart:io';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/request_claim_response_model.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';

class ClaimVoucherRepositoryImpl implements ClaimVoucherRepository {
  final ClaimVoucherDatasource remoteDatasource;

  ClaimVoucherRepositoryImpl(this.remoteDatasource);

  @override
  Future<RequestClaimResponseModel> requestClaim({required File image}) {
    return remoteDatasource.requestClaim(image: image);
  }

  @override
  Future<ApprovedVouchersResponseModel> getApprovedVouchers({
    required int page,
  }) async {
    return remoteDatasource.getApprovedVouchers(page: page);
  }
}
