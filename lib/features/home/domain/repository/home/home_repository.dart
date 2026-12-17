import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

abstract class HomeRepository {
  Future<HomeResponseModel> getHomeData({int rmcPage = 1, int rmcLimit = 10});
}