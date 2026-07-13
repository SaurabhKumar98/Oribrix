import 'package:housizy/features/orders/domain/models/track/tracking_model.dart';

abstract class TrackingRepository {
  Future<TrackingModel> getTrackingDetails();
}
