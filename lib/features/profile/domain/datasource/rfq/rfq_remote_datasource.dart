import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';

abstract class RfqRemoteDatasource {
  Future<RFQCategoryResponseModel> getCategories();

  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
  });

  Future<void> submitRFQ({required SubmitRfqRequestModel});

  Future<RfqHistoryResponseModel> getRFQHistory();
}
