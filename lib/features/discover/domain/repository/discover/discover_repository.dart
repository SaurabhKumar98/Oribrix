import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';

abstract class DiscoverRepository {
  Future<DiscoverResponseModel> getDiscoverData({
    String? name,
    int page = 1,
    int limit = 10,
  });
}
