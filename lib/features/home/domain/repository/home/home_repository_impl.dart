import 'package:housizy/features/home/domain/datasource/home/home_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource remoteDatasource;

  HomeRepositoryImpl(this.remoteDatasource);

  @override
  Future<HomeResponseModel> getHomeData() {
    return remoteDatasource.getHomeData();
  }

  @override
  Future<HomeResponseModel> getHomeSection({
    required String section,
    required int page,
    int limit = 10,
  }) {
    return remoteDatasource.getHomeSection(
      section: section,
      page: page,
      limit: limit,
    );
  }

  @override
  Future<BestSellersResponseModel> getBestSellers({required int page}) {
    return remoteDatasource.getBestSellers(page: page);
  }

  @override
  Future<HomeBroadCastResponseModel> getBroadCastData() {
    return remoteDatasource.getBroadCastData();
  }

  @override
  Future<HomeCategoryWiseResponseModel> getCategoryWiseProducts({
    required int page,
  }) {
    return remoteDatasource.getCategoryWiseProducts(page: page);
  }
}