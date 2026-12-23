import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';

abstract class SearchRepository {
  Future<SearchResponseModel> getSearchProducts({
    required String query,
    int page = 1,
    int limit = 12,
  });

  Future<GeneralModel> clearSearchHistory();
}
