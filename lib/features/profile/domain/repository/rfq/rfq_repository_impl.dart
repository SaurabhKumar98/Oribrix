import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/submit_rfq_request_model.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';

class RfqRepositoryImpl implements RfqRepository {
  final RfqRemoteDatasource datasource;

  RfqRepositoryImpl(this.datasource);

  @override
  Future<RFQCategoryResponseModel> getCategories({String? search}) {
    return datasource.getCategories(search: search);
  }

  @override
  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
    String? search,
  }) {
    return datasource.getSubCategories(categoryId: categoryId, search: search);
  }

  @override
  Future<void> submitRFQ({required SubmitRfqRequestModel request}) {
    return datasource.submitRFQ(request: request);
  }

  @override
  Future<RfqHistoryResponseModel> getRFQHistory({
    required int page,
    int limit = 5,
  }) {
    return datasource.getRFQHistory(page: page, limit: limit);
  }

  @override
  Future<RfqHistory> getRfqDetail({required String rfqId}) {
    return datasource.getRfqDetail(rfqId: rfqId);
  }

  @override
  Future<void> updatePendingRfq({
    required String rfqId,
    required String notes,
    required List<RfqProductRequest> products,
  }) {
    return datasource.updatePendingRfq(
      rfqId: rfqId,
      notes: notes,
      products: products,
    );
  }

  @override
  Future<GeneralModel> placeCodOrder({required String rfqId}) {
    return datasource.placeCodOrder(rfqId: rfqId);
  }

  @override
  Future<void> deleteRfq({required String rfqId}) {
    return datasource.deleteRfq(rfqId: rfqId);
  }
}
