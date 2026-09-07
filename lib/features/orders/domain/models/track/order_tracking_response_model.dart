class OrderTrackingResponseModel {
  final bool success;
  final String message;
  final OrderTrackingModel? data;

  const OrderTrackingResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory OrderTrackingResponseModel.fromJson(Map<String, dynamic> json) {
    return OrderTrackingResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] == null
          ? null
          : OrderTrackingModel.fromJson(json["data"]),
    );
  }
}

class OrderTrackingModel {
  final String orderId;
  final String currentStatus;
  final String estimatedDelivery;
  final List<TrackingTimelineModel> trackingTimeline;
  final LogisticsModel? logistics;

  const OrderTrackingModel({
    required this.orderId,
    required this.currentStatus,
    required this.estimatedDelivery,
    required this.trackingTimeline,
    this.logistics,
  });

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    return OrderTrackingModel(
      orderId: json["orderId"] ?? "",
      currentStatus: json["currentStatus"] ?? "",
      estimatedDelivery: json["estimatedDelivery"] ?? "",
      trackingTimeline: (json["trackingTimeline"] as List<dynamic>? ?? [])
          .map((e) => TrackingTimelineModel.fromJson(e))
          .toList(),
      logistics: json["logistics"] == null
          ? null
          : LogisticsModel.fromJson(json["logistics"]),
    );
  }
}

class TrackingTimelineModel {
  final String stage;
  final String title;
  final String description;
  final String timestamp;
  final bool isCompleted;

  const TrackingTimelineModel({
    required this.stage,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.isCompleted,
  });

  factory TrackingTimelineModel.fromJson(Map<String, dynamic> json) {
    return TrackingTimelineModel(
      stage: json["stage"] ?? "",
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      timestamp: json["timestamp"] ?? "",
      isCompleted: json["isCompleted"] ?? false,
    );
  }
}

class LogisticsModel {
  final String partnerName;
  final String awbNumber;
  final String trackingUrl;
  final DriverDetailsModel? driverDetails;

  const LogisticsModel({
    required this.partnerName,
    required this.awbNumber,
    required this.trackingUrl,
    this.driverDetails,
  });

  factory LogisticsModel.fromJson(Map<String, dynamic> json) {
    return LogisticsModel(
      partnerName: json["partnerName"] ?? "",
      awbNumber: json["awbNumber"] ?? "",
      trackingUrl: json["trackingUrl"] ?? "",
      driverDetails: json["driverDetails"] == null
          ? null
          : DriverDetailsModel.fromJson(json["driverDetails"]),
    );
  }
}

class DriverDetailsModel {
  final String name;
  final String phone;
  final String liveLocationUrl;

  const DriverDetailsModel({
    required this.name,
    required this.phone,
    required this.liveLocationUrl,
  });

  factory DriverDetailsModel.fromJson(Map<String, dynamic> json) {
    return DriverDetailsModel(
      name: json["name"] ?? "",
      phone: json["phone"] ?? "",
      liveLocationUrl: json["liveLocationUrl"] ?? "",
    );
  }
}
