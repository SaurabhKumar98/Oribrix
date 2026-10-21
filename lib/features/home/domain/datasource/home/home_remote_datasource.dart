import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_broadcast_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_category_wise_response_model.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

abstract class HomeRemoteDatasource {
  Future<HomeResponseModel> getHomeData();

  Future<HomeResponseModel> getHomeSection({
    required String section,
    required int page,
    int limit = 10,
  });

  Future<BestSellersResponseModel> getBestSellers({required int page});

  Future<HomeBroadCastResponseModel> getBroadCastData();

  Future<HomeCategoryWiseResponseModel> getCategoryWiseProducts({
    required int page,
  });
}