import 'package:housizy/features/home/domain/models/home_response_model.dart';

import '../datasource/home_remote_datasource.dart';
import 'home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource remoteDatasource;

  HomeRepositoryImpl(this.remoteDatasource);

  @override
  Future<HomeResponseModel> getHomeData() {
    return remoteDatasource.getHomeData();
  }
}
