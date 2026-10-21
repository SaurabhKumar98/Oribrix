import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'home_remote_datasource.dart';

class HomeRemoteDatasourceImpl extends BaseRemoteDatasource
    implements HomeRemoteDatasource {
  final ApiClient apiClient;
  HomeRemoteDatasourceImpl(this.apiClient);

  @override
  Future<HomeResponseModel> getHomeData() async {
    return apiClient.get(
      url: ApiConstants.home,
      parser: HomeResponseModel.fromJson,
    );
  }

  @override
  Future<HomeResponseModel> getHomeSection({
    required String section,
    required int page,
    int limit = 10,
  }) {
    return apiClient.get(
      url: ApiConstants.home,
      queryParameters: {'section': section, 'page': page, 'limit': limit},
      parser: HomeResponseModel.fromJson,
    );
  }

  @override
  Future<BestSellersResponseModel> getBestSellers({required int page}) {
    return apiClient.get(
      url: ApiConstants.bestSellers,
      queryParameters: {'page': page, 'limit': 5},
      parser: BestSellersResponseModel.fromJson,
    );
  }

  @override
  Future<HomeBroadCastResponseModel> getBroadCastData() {
    return apiClient.get(
      url: ApiConstants.homebroadCast,
      parser: HomeBroadCastResponseModel.fromJson,
    );
  }

  @override
  Future<HomeCategoryWiseResponseModel> getCategoryWiseProducts({
    required int page,
  }) {
    return apiClient.get(
      url: ApiConstants.categoryWiseProducts,
      queryParameters: {'page': page, 'limit': 5},
      parser: HomeCategoryWiseResponseModel.fromJson,
    );
  }
}