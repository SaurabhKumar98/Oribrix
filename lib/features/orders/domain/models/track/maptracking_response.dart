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
  final bool isReturn;
  final String trackingType;
  final MapPointModel warehouse;
  final MapPointModel userLocation;
  final MapPointModel? origin;
  final MapPointModel? destination;
  final DriverLocationModel? driverLocation;
  final RouteInfoModel? route;

  const MapTrackingModel({
    this.isReturn = false,
    this.trackingType = '',
    required this.warehouse,
    required this.userLocation,
    this.origin,
    this.destination,
    this.driverLocation,
    this.route,
  });

  bool get isReturnTrip =>
      isReturn || trackingType.trim().toUpperCase() == 'RETURN';

  /// Customer address is the start of a return. The warehouse is the start of a delivery.
  MapPointModel get pickupPoint {
    if (!isReturnTrip) return warehouse;
    final start = origin ?? userLocation;
    return start.hasCoordinates ? start : userLocation;
  }

  /// A return ends at the vendor warehouse. A delivery ends at the customer.
  MapPointModel get dropPoint {
    if (!isReturnTrip) return userLocation;
    final end = destination;
    if (end != null && end.hasCoordinates) return end;
    return warehouse;
  }

  factory MapTrackingModel.fromJson(Map<String, dynamic> json) {
    final trackingType = (json['trackingType'] ?? '').toString();
    final driver = json['driver'] ?? json['driverLocation'];
    return MapTrackingModel(
      isReturn:
          json['isReturn'] == true || trackingType.toUpperCase() == 'RETURN',
      trackingType: trackingType,
      warehouse: MapPointModel.fromJson(json['warehouse'] ?? {}),
      userLocation: MapPointModel.fromJson(json['userLocation'] ?? {}),
      origin: json['origin'] is Map
          ? MapPointModel.fromJson(
              Map<String, dynamic>.from(json['origin'] as Map),
            )
          : null,
      destination: json['destination'] is Map
          ? MapPointModel.fromJson(
              Map<String, dynamic>.from(json['destination'] as Map),
            )
          : null,
      driverLocation: driver is Map
          ? DriverLocationModel.fromJson(Map<String, dynamic>.from(driver))
          : null,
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

  bool get hasCoordinates =>
      !(latitude == 0 && longitude == 0) &&
      latitude.abs() <= 90 &&
      longitude.abs() <= 180;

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