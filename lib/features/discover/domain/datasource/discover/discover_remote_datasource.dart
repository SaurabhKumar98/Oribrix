import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';

abstract class DiscoverRemoteDatasource {
  Future<DiscoverResponseModel> getDiscoverData();
}
