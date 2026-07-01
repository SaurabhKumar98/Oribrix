import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/track/tracking_model.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDatasource datasource;

  TrackingRepositoryImpl(this.datasource);

  @override
  Future<TrackingModel> getTrackingDetails() {
    return datasource.getTrackingDetails();
  }
}
