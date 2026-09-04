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
  Future<RfqHistoryResponseModel> getRFQHistory({required int page}) {
    return datasource.getRFQHistory(page: page);
  }

  @override
  Future<GeneralModel> placeCodOrder({required String rfqId}) {
    return datasource.placeCodOrder(rfqId: rfqId);
  }
}
