import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';

abstract class SearchRepository {
  Future<SearchResponseModel> getSearchProducts({required String query});

  Future<GeneralModel> clearSearchHistory();
}
