import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

abstract class HomeRemoteDatasource {
  Future<HomeResponseModel> getHomeData({
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  });

  /// Existing home payload: best sellers, recommended, new arrivals, small prices.
  Future<HomeResponseModel> getHomeSections();

  Future<HomeResponseModel> getHomeFeed({
    required int page,
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  });
}