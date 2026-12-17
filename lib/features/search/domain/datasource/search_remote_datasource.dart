import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';

abstract class SearchRemoteDatasource {
  Future<SearchResponseModel> getSearchProducts({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  });

  Future<GeneralModel> clearSearchHistory();
}
