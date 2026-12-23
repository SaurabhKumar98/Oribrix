import 'package:housizy/features/home/domain/datasource/home/home_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource remoteDatasource;

  HomeRepositoryImpl(this.remoteDatasource);

  @override
  Future<HomeResponseModel> getHomeData({
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  }) {
    return remoteDatasource.getHomeData(limit: limit, rmcLimit: rmcLimit, q: q);
  }

  @override
  Future<HomeResponseModel> getHomeSections() {
    return remoteDatasource.getHomeSections();
  }

  @override
  Future<HomeResponseModel> getHomeFeed({
    required int page,
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  }) {
    return remoteDatasource.getHomeFeed(
      page: page,
      limit: limit,
      rmcLimit: rmcLimit,
      q: q,
    );
  }
}