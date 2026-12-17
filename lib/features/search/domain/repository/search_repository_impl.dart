import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/search/domain/datasource/search_remote_datasource.dart';
import 'package:housizy/features/search/domain/models/search_response_model.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDatasource datasource;
  SearchRepositoryImpl(this.datasource);

  @override
  Future<SearchResponseModel> getSearchProducts({
    required String query,
    int page = 1,
    int limit = 10,
  }) {
    return datasource.getSearchProducts(
      searchQuery: query,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<GeneralModel> clearSearchHistory() {
    return datasource.clearSearchHistory();
  }
}
