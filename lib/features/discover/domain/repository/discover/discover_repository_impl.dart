import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  final DiscoverRemoteDatasource remoteDatasource;

  DiscoverRepositoryImpl(this.remoteDatasource);

  @override
  Future<DiscoverResponseModel> getDiscoverData({
    String? name,
    int page = 1,
    int limit = 10,
  }) {
    return remoteDatasource.getDiscoverData(
      name: name,
      page: page,
      limit: limit,
    );
  }
}
