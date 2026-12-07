import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/submit_rfq_request_model.dart';

abstract class RfqRemoteDatasource {
  Future<RFQCategoryResponseModel> getCategories({String? search});

  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    String? search,
  });

  Future<void> submitRFQ({required SubmitRfqRequestModel request});

  Future<RfqHistoryResponseModel> getRFQHistory({
    required int page,
    int limit = 5,
  });

  Future<RfqHistory> getRfqDetail({required String rfqId});

  Future<void> updatePendingRfq({
    required String rfqId,
    required String notes,
    required List<RfqProductRequest> products,
  });

  Future<GeneralModel> placeCodOrder({required String rfqId});

  Future<void> deleteRfq({required String rfqId});
}
