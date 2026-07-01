import 'package:housizy/features/discover/domain/datasource/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/models/discover_response_model.dart';
import 'package:housizy/features/discover/domain/repository/discover_repository.dart';

class DiscoverRepositoryImpl implements DiscoverRepository {
  final DiscoverRemoteDatasource remoteDatasource;

  DiscoverRepositoryImpl(this.remoteDatasource);

  @override
  Future<DiscoverResponseModel> getDiscoverData() async {
    return await remoteDatasource.getDiscoverData();
  }
}
