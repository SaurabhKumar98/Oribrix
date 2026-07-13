import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/track/tracking_model.dart';
import 'package:housizy/features/orders/domain/models/track/tracking_step_model.dart';

class TrackingRemoteDatasourceImpl implements TrackingRemoteDatasource {
  @override
  Future<TrackingModel> getTrackingDetails() async {
    await Future.delayed(const Duration(milliseconds: 400));

    return TrackingModel(
      mapImage: "assets/images/map.png",

      warningTitle: "+6 min delay · Heavy rain on ORR",

      warningSubtitle:
          "Waterlogging near Marathahalli bridge · Driver rerouting via Varthur Road.",

      tags: const ["Severe rain", "Road waterlogged", "Auto reroute"],

      steps: const [
        TrackingStepModel(
          step: 1,
          title: "Accepted",
          subtitle: "Completed",
          completed: true,
          active: false,
        ),

        TrackingStepModel(
          step: 2,
          title: "Picking",
          subtitle: "Completed",
          completed: true,
          active: false,
        ),

        TrackingStepModel(
          step: 3,
          title: "Packed",
          subtitle: "Completed",
          completed: true,
          active: false,
        ),

        TrackingStepModel(
          step: 4,
          title: "Dispatched",
          subtitle: "Completed",
          completed: true,
          active: false,
        ),

        TrackingStepModel(
          step: 5,
          title: "Arriving",
          subtitle: "In progress · 4 min ago",
          completed: false,
          active: true,
        ),

        TrackingStepModel(
          step: 6,
          title: "Delivered",
          subtitle: "Pending",
          completed: false,
          active: false,
        ),
      ],
    );
  }
}
