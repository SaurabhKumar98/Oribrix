import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_coupon_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_request_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/claim_voucher_response_model.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';

class ClaimVoucherRepositoryImpl implements ClaimVoucherRepository {
  final ClaimVoucherDatasource remoteDatasource;

  ClaimVoucherRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<ClaimVoucherResponseModel>> claimVoucher({
    required ClaimVoucherRequestModel request,
  }) async {
    try {
      final response = await remoteDatasource.claimVoucher(request: request);

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }

  @override
  Future<Result<ApprovedCouponResponseModel>> getApprovedCoupons() async {
    try {
      final response = await remoteDatasource.getApprovedCoupons();

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }
}
