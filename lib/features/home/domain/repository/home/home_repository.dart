import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

abstract class HomeRepository {
  Future<HomeResponseModel> getHomeData({
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  });

  Future<HomeResponseModel> getHomeSections();

  Future<HomeResponseModel> getHomeFeed({
    required int page,
    int limit = 12,
    int rmcLimit = 4,
    String? q,
  });
}