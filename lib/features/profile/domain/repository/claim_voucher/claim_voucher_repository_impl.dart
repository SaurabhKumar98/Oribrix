import 'dart:io';

import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/request_claim_response_model.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';

class ClaimVoucherRepositoryImpl implements ClaimVoucherRepository {
  final ClaimVoucherDatasource remoteDatasource;

  ClaimVoucherRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<RequestClaimResponseModel>> requestClaim({
    required File image,
  }) async {
    try {
      final response = await remoteDatasource.requestClaim(image: image);

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }

  @override
  Future<Result<ApprovedVouchersResponseModel>> getApprovedVouchers() async {
    try {
      final response = await remoteDatasource.getApprovedVouchers();

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }
}
