double _d(dynamic v) => (v as num?)?.toDouble() ?? 0.0;

class MapTrackingResponseModel {
  final bool success;
  final String message;
  final MapTrackingModel? data;

  const MapTrackingResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory MapTrackingResponseModel.fromJson(Map<String, dynamic> json) {
    return MapTrackingResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] == null ? null : MapTrackingModel.fromJson(json['data']),
    );
  }
}

class MapTrackingModel {
  final MapPointModel warehouse;
  final MapPointModel userLocation;
  final DriverLocationModel? driverLocation;
  final RouteInfoModel? route;

  const MapTrackingModel({
    required this.warehouse,
    required this.userLocation,
    this.driverLocation,
    this.route,
  });

  factory MapTrackingModel.fromJson(Map<String, dynamic> json) {
    return MapTrackingModel(
      warehouse: MapPointModel.fromJson(json['warehouse'] ?? {}),
      userLocation: MapPointModel.fromJson(json['userLocation'] ?? {}),
      driverLocation: json['driverLocation'] == null
          ? null
          : DriverLocationModel.fromJson(json['driverLocation']),
      route: json['route'] == null ? null : RouteInfoModel.fromJson(json['route']),
    );
  }
}

/// Used for both warehouse and userLocation (name/address differ per source)
class MapPointModel {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const MapPointModel({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  factory MapPointModel.fromJson(Map<String, dynamic> json) {
    return MapPointModel(
      name: json['name'] ?? json['fullName'] ?? '',
      address: json['address'] ?? '',
      latitude: _d(json['latitude']),
      longitude: _d(json['longitude']),
    );
  }
}

class DriverLocationModel {
  final String name;
  final String phone;
  final String vehicleModel;
  final String vehicleNumber;
  final double latitude;
  final double longitude;
  final double progressPercentage;

  const DriverLocationModel({
    required this.name,
    required this.phone,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.latitude,
    required this.longitude,
    required this.progressPercentage,
  });

  factory DriverLocationModel.fromJson(Map<String, dynamic> json) {
    return DriverLocationModel(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      vehicleModel: json['vehicleModel'] ?? '',
      vehicleNumber: json['vehicleNumber'] ?? '',
      latitude: _d(json['latitude']),
      longitude: _d(json['longitude']),
      progressPercentage: _d(json['progressPercentage']),
    );
  }
}

class RouteInfoModel {
  final double distanceKm;
  final int estimatedDurationMinutes;

  const RouteInfoModel({
    required this.distanceKm,
    required this.estimatedDurationMinutes,
  });

  factory RouteInfoModel.fromJson(Map<String, dynamic> json) {
    return RouteInfoModel(
      distanceKm: _d(json['distanceKm']),
      estimatedDurationMinutes:
          (json['estimatedDurationMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}