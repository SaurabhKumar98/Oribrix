import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/submit_rfq_request_model.dart';

class RfqRemoteDatasourceImpl implements RfqRemoteDatasource {
  final ApiClient apiClient;
  RfqRemoteDatasourceImpl(this.apiClient);

  @override
  Future<RFQCategoryResponseModel> getCategories({String? search}) {
    return apiClient.get(
      url: ApiConstants.RFQProducts,
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'name': search.trim(),
      },
      parser: RFQCategoryResponseModel.fromJson,
    );
  }

  @override
  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    String? search,
  }) {
    return apiClient.get(
      url: ApiConstants.RFQProducts,
      queryParameters: {
        'categoryId': categoryId,
        if (search != null && search.trim().isNotEmpty) 'name': search.trim(),
      },
      parser: RfqSubCategoryResponseModel.fromJson,
    );
  }

  @override
  Future<void> submitRFQ({required SubmitRfqRequestModel request}) async {
    final formData = FormData.fromMap({
      'addressId': request.addressId,

      'productIds': jsonEncode(
        request.productIds.map((product) => product.toJson()).toList(),
      ),

      if (request.needBy != null)
        'needBy': request.needBy!.toUtc().toIso8601String(),

      'notes': request.notes,

      if (request.document != null)
        'document': await MultipartFile.fromFile(
          request.document!.path ?? '',
          filename: request.document?.path?.split('/').last,
        ),
    });

    return apiClient.postVoid(url: ApiConstants.RFQ, data: formData);
  }

  @override
  Future<RfqHistoryResponseModel> getRFQHistory({
    required int page,
    int limit = 5,
  }) {
    return apiClient.get(
      url: ApiConstants.RFQ,
      queryParameters: {"page": page, "limit": limit},
      parser: RfqHistoryResponseModel.fromJson,
    );
  }

  @override
  Future<RfqHistory> getRfqDetail({required String rfqId}) {
    return apiClient.get(
      url: '${ApiConstants.RFQ}/$rfqId',
      parser: parseRfqDetail,
    );
  }

  @override
  Future<void> updatePendingRfq({
    required String rfqId,
    required String notes,
    required List<RfqProductRequest> products,
  }) async {
    await apiClient.patch<bool>(
      url: '${ApiConstants.RFQ}/$rfqId',
      data: {
        'notes': notes,
        'productIds': products.map((product) => product.toJson()).toList(),
      },
      parser: (_) => true,
    );
  }

  @override
  Future<void> deleteRfq({required String rfqId}) {
    return apiClient.deleteVoid(url: '${ApiConstants.RFQ}/$rfqId');
  }

  @override
  Future<GeneralModel> placeCodOrder({required String rfqId}) {
    final url = "${ApiConstants.RFQ}/$rfqId/accept";

    return apiClient.post(
      url: url,
      data: {"paymentMethod": "COD"},
      parser: GeneralModel.fromJson,
    );
  }
}
