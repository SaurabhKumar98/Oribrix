import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';

class RfqRemoteDatasourceImpl implements RfqRemoteDatasource {
  final ApiClient apiClient;
  RfqRemoteDatasourceImpl(this.apiClient);

  @override
  Future<RFQCategoryResponseModel> getCategories() {
    return apiClient.get(
      url: ApiConstants.RFQ,
      parser: RFQCategoryResponseModel.fromJson,
    );
  }

  @override
  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
  }) {
    return apiClient.get(
      url: "${ApiConstants.RFQ}?categoryId=$categoryId",
      parser: RfqSubCategoryResponseModel.fromJson,
    );
  }

  @override
  Future<void> submitRFQ({required SubmitRfqRequestModel}) {
    return apiClient.postVoid(
      url: ApiConstants.submitRFQ,
      data: SubmitRfqRequestModel,
    );
  }
}
