import 'package:housizy/features/home/domain/datasource/home/home_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDatasource remoteDatasource;

  HomeRepositoryImpl(this.remoteDatasource);

  @override
  Future<HomeResponseModel> getHomeData({int rmcPage = 1, int rmcLimit = 10}) {
    return remoteDatasource.getHomeData(rmcPage: rmcPage, rmcLimit: rmcLimit);
  }
}