import 'package:housizy/features/discover/domain/models/discover_response_model.dart';

abstract class DiscoverRepository {
  Future<DiscoverResponseModel> getDiscoverData();
}
