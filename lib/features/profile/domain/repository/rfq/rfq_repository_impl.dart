import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_category_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_sub_category_response_model.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';

class RfqRepositoryImpl implements RfqRepository {
  final RfqRemoteDatasource datasource;

  RfqRepositoryImpl(this.datasource);

  @override
  Future<RFQCategoryResponseModel> getCategories() {
    return datasource.getCategories();
  }

  @override
  Future<RfqSubCategoryResponseModel> getSubCategories({
    required String categoryId,
  }) {
    return datasource.getSubCategories(categoryId: categoryId);
  }

  @override
  Future<void> submitRFQ({required SubmitRfqRequestModel}) {
    return datasource.submitRFQ(SubmitRfqRequestModel: SubmitRfqRequestModel);
  }

  @override
  Future<RfqHistoryResponseModel> getRFQHistory() {
    return datasource.getRFQHistory();
  }
}
