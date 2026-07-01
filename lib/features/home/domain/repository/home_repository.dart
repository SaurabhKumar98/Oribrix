import 'package:housizy/features/home/domain/models/home_response_model.dart';

abstract class HomeRepository {
  Future<HomeResponseModel> getHomeData();
}
