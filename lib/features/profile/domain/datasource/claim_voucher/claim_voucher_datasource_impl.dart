import 'dart:io';
import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/approved_vouchers_response_model.dart';
import 'package:housizy/features/profile/domain/models/claim_voucher/request_claim_response_model.dart';

class ClaimVoucherDatasourceImpl extends BaseRemoteDatasource
    implements ClaimVoucherDatasource {
  final ApiClient apiClient;

  ClaimVoucherDatasourceImpl(this.apiClient);

  @override
  Future<RequestClaimResponseModel> requestClaim({required File image}) async {
    final formData = FormData.fromMap({
      "img": await MultipartFile.fromFile(
        image.path,
        filename: image.path.split('/').last,
      ),
    });

    return await apiClient.post(
      url: ApiConstants.requestclaim,
      data: formData,
      parser: (json) => RequestClaimResponseModel.fromJson(json),
    );
  }

  @override
  Future<ApprovedVouchersResponseModel> getApprovedVouchers({
    required int page,
  }) async {
    return await apiClient.get(
      url: ApiConstants.allVouchers,
      queryParameters: {'page': page, 'limit': 5},
      parser: (json) => ApprovedVouchersResponseModel.fromJson(json),
    );
  }
}
