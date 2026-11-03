import 'package:flutter/foundation.dart';

double _toDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim()) ?? 0;
}

/// Accept latitude/longitude under common API shapes.
double _latFrom(Map<String, dynamic> json) {
  final location = json['location'];
  final coords = json['coordinates'];

  if (location is Map) {
    final m = Map<String, dynamic>.from(location);
    final nested = _toDouble(m['latitude'] ?? m['lat']);
    if (nested != 0) return nested;
  }

  if (coords is List && coords.length >= 2) {
    // GeoJSON-style [lng, lat]
    return _toDouble(coords[1]);
  }

  return _toDouble(json['latitude'] ?? json['lat']);
}

double _lngFrom(Map<String, dynamic> json) {
  final location = json['location'];
  final coords = json['coordinates'];

  if (location is Map) {
    final m = Map<String, dynamic>.from(location);
    final nested = _toDouble(m['longitude'] ?? m['lng'] ?? m['lon']);
    if (nested != 0) return nested;
  }

  if (coords is List && coords.length >= 2) {
    // GeoJSON-style [lng, lat]
    return _toDouble(coords[0]);
  }

  return _toDouble(json['longitude'] ?? json['lng'] ?? json['lon']);
}

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

String _str(dynamic v) => v?.toString() ?? '';

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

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
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] == null
          ? null
          : OrderTrackingModel.fromJson(_map(json['data'])),
    );
  }
}

class OrderTrackingModel {
  final String orderId;
  final String currentStatus;
  final String estimatedDelivery;
  final List<TrackingTimelineModel> trackingTimeline;
  final WarehouseModel? warehouse;
  final DestinationModel? destination;
  final LogisticsModel? logistics;
  final List<ShipmentModel> shipments;

  const OrderTrackingModel({
    required this.orderId,
    required this.currentStatus,
    required this.estimatedDelivery,
    required this.trackingTimeline,
    this.warehouse,
    this.destination,
    this.logistics,
    this.shipments = const [],
  });

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    return OrderTrackingModel(
      orderId: _str(json['orderId']),
      currentStatus: _str(json['currentStatus']),
      estimatedDelivery: _str(json['estimatedDelivery']),
      trackingTimeline: (json['trackingTimeline'] as List? ?? [])
          .map((e) => TrackingTimelineModel.fromJson(_map(e)))
          .toList(),
      warehouse: json['warehouse'] == null
          ? null
          : WarehouseModel.fromJson(_map(json['warehouse'])),
      destination: () {
        final hasDestination = json['destination'] != null;
        final hasUserLocation = json['userLocation'] != null;

        debugPrint(
          '🗺️ [PARSE] destination key present=$hasDestination, '
          'userLocation key present=$hasUserLocation',
        );

        if (!hasDestination && !hasUserLocation) {
          debugPrint(
            '🗺️ [PARSE] ❌ destination address missing because '
            'both destination and userLocation are null in API',
          );
          return null;
        }

        final source = hasDestination ? 'destination' : 'userLocation';
        final raw = _map(json['destination'] ?? json['userLocation']);

        debugPrint(
          '🗺️ [PARSE] using $source raw keys=${raw.keys.toList()} '
          'address=${raw['address']} fullName=${raw['fullName']} '
          'city=${raw['city']} state=${raw['state']} '
          'pinCode=${raw['pinCode']} pincode=${raw['pincode']} '
          'lat=${raw['latitude']} lng=${raw['longitude']}',
        );

        return DestinationModel.fromJson(raw);
      }(),
      logistics: json['logistics'] == null
          ? null
          : LogisticsModel.fromJson(_map(json['logistics'])),
      shipments: (json['shipments'] as List? ?? [])
          .map((e) => ShipmentModel.fromJson(_map(e)))
          .toList(),
    );
  }

  List<ShipmentModel> get effectiveShipments {
    if (shipments.isNotEmpty) {
      return shipments;
    }

    return [
      ShipmentModel(
        id: '',
        status: currentStatus,
        estimatedDelivery: estimatedDelivery,
        items: const [],
        trackingTimeline: trackingTimeline,
        warehouse: warehouse,
        logistics: logistics,
      ),
    ];
  }
}

class ShipmentModel {
  final String id;
  final String status;
  final String estimatedDelivery;
  final List<ShipmentItemModel> items;
  final List<TrackingTimelineModel> trackingTimeline;
  final WarehouseModel? warehouse;
  final LogisticsModel? logistics;

  const ShipmentModel({
    required this.id,
    required this.status,
    required this.estimatedDelivery,
    required this.items,
    required this.trackingTimeline,
    this.warehouse,
    this.logistics,
  });

  factory ShipmentModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['products'];
    final rawTimeline = json['trackingTimeline'] ?? json['timeline'];

    return ShipmentModel(
      id: _str(json['_id'] ?? json['shipmentId'] ?? json['id']),
      status: _str(json['status'] ?? json['currentStatus']),
      estimatedDelivery: _str(json['estimatedDelivery']),
      items: (rawItems as List? ?? [])
          .map((e) => ShipmentItemModel.fromJson(_map(e)))
          .toList(),
      trackingTimeline: (rawTimeline as List? ?? [])
          .map((e) => TrackingTimelineModel.fromJson(_map(e)))
          .toList(),
      warehouse: json['warehouse'] == null
          ? null
          : WarehouseModel.fromJson(_map(json['warehouse'])),
      logistics: json['logistics'] == null
          ? null
          : LogisticsModel.fromJson(_map(json['logistics'])),
    );
  }
}

class ShipmentItemModel {
  final String productId;
  final String name;
  final String image;
  final int quantity;
  final double price;
  final double unitPrice;
  final double totalAmount;
  final double tax;

  const ShipmentItemModel({
    required this.productId,
    required this.name,
    required this.image,
    required this.quantity,
    required this.price,
    this.unitPrice = 0,
    this.totalAmount = 0,
    this.tax = 0,
  });

  double get lineTotal {
    if (totalAmount > 0) {
      return totalAmount;
    }

    return unitPrice * (quantity > 0 ? quantity : 1);
  }

  double get priceExcludingTax {
    final value = lineTotal - tax;

    return value < 0 ? 0 : value;
  }

  factory ShipmentItemModel.fromJson(Map<String, dynamic> json) {
    final product = _map(json['product']);

    return ShipmentItemModel(
      productId: _str(json['productId'] ?? json['itemId'] ?? product['_id']),
      name: _str(json['name'] ?? json['productName'] ?? product['name']),
      image: _str(
        json['productImage'] ??
            json['image'] ??
            json['thumbnail'] ??
            product['image'] ??
            product['thumbnail'],
      ),
      quantity: _toInt(json['quantity'] ?? json['qty'] ?? json['itemCount']),
      price: _toDouble(
        json['sellingPrice'] ??
            json['price'] ??
            json['unitPrice'] ??
            json['totalPrice'],
      ),
      unitPrice: _toDouble(
        json['unitPrice'] ?? json['price'] ?? json['sellingPrice'],
      ),
      totalAmount: _toDouble(
        json['totalAmount'] ?? json['totalPrice'] ?? json['itemSubTotal'],
      ),
      tax: _toDouble(json['itemTax'] ?? json['tax'] ?? json['gst']),
    );
  }
}

class WarehouseModel {
  final String id;
  final String name;
  final String address;
  final String pincode;
  final double latitude;
  final double longitude;

  const WarehouseModel({
    required this.id,
    required this.name,
    required this.address,
    required this.pincode,
    required this.latitude,
    required this.longitude,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) {
    return WarehouseModel(
      id: _str(json['id']),
      name: _str(json['name']),
      address: _str(json['address']),
      pincode: _str(json['pincode']),
      latitude: _latFrom(json),
      longitude: _lngFrom(json),
    );
  }
}

class DestinationModel {
  final String fullName;
  final String mobileNo;
  final String address;
  final String city;
  final String state;
  final String pinCode;
  final double latitude;
  final double longitude;

  const DestinationModel({
    required this.fullName,
    required this.mobileNo,
    required this.address,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.latitude,
    required this.longitude,
  });

  factory DestinationModel.fromJson(Map<String, dynamic> json) {
    final model = DestinationModel(
      fullName: _str(json['fullName']),
      mobileNo: _str(json['mobileNo']),
      address: _str(json['address']),
      city: _str(json['city']),
      state: _str(json['state']),
      pinCode: _str(json['pinCode'] ?? json['pincode']),
      latitude: _latFrom(json),
      longitude: _lngFrom(json),
    );

    debugPrint(
      '🗺️ [DEST] parsed fullName="${model.fullName}" '
      'address="${model.address}" city="${model.city}" '
      'state="${model.state}" pinCode="${model.pinCode}" '
      'lat=${model.latitude} lng=${model.longitude} '
      'displayAddress="${model.displayAddress}"',
    );

    if (model.address.trim().isEmpty) {
      debugPrint(
        '🗺️ [DEST] ⚠️ address field is empty — '
        'UI will fall back to city/state/pin/fullName/default',
      );
    }

    return model;
  }

  /// Prefer a readable delivery line for the map panel.
  String get displayAddress {
    final parts = <String>[
      if (address.trim().isNotEmpty) address.trim(),
      if (city.trim().isNotEmpty) city.trim(),
      if (state.trim().isNotEmpty) state.trim(),
      if (pinCode.trim().isNotEmpty) pinCode.trim(),
    ];

    if (parts.isNotEmpty) {
      final value = parts.join(', ');
      debugPrint('🗺️ [DEST] displayAddress from parts="$value"');
      return value;
    }

    if (fullName.trim().isNotEmpty) {
      debugPrint(
        '🗺️ [DEST] displayAddress fallback to fullName="$fullName"',
      );
      return fullName.trim();
    }

    debugPrint(
      '🗺️ [DEST] ❌ displayAddress empty — all fields blank, '
      'using placeholder "Delivery address"',
    );
    return 'Delivery address';
  }
}

class TrackingTimelineModel {
  final String stage;
  final String title;
  final String description;
  final bool isCompleted;
  final String? completedAt;
  final String? date;
  final String? time;
  final int? timestampMs;

  const TrackingTimelineModel({
    required this.stage,
    required this.title,
    required this.description,
    required this.isCompleted,
    this.completedAt,
    this.date,
    this.time,
    this.timestampMs,
  });

  /// Backend `date` + `time` when completed (e.g. "02 Nov 2026, 05:08 PM").
  String? get displayDateTime {
    if (!isCompleted) return null;
    final d = date?.trim() ?? '';
    final t = time?.trim() ?? '';
    if (d.isNotEmpty && t.isNotEmpty) return '$d, $t';
    if (d.isNotEmpty) return d;
    if (t.isNotEmpty) return t;
    final iso = completedAt?.trim() ?? '';
    return iso.isEmpty ? null : iso;
  }

  factory TrackingTimelineModel.fromJson(Map<String, dynamic> json) {
    final rawTs = json['timestamp'];
    int? tsMs;
    if (rawTs is num) {
      tsMs = rawTs.toInt();
    } else if (rawTs != null) {
      tsMs = int.tryParse(rawTs.toString());
    }

    final completed = json['isCompleted'] == true;

    return TrackingTimelineModel(
      stage: _str(json['stage']),
      title: _str(json['title']),
      description: _str(json['description']),
      isCompleted: completed,
      completedAt: completed ? _nullableStr(json['completedAt']) : null,
      date: completed ? _nullableStr(json['date']) : null,
      time: completed ? _nullableStr(json['time']) : null,
      timestampMs: completed ? tsMs : null,
    );
  }
}

String? _nullableStr(dynamic v) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? null : s;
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
      partnerName: _str(json['partnerName']),
      awbNumber: _str(json['awbNumber']),
      trackingUrl: _str(json['trackingUrl']),
      driverDetails: json['driverDetails'] == null
          ? null
          : DriverDetailsModel.fromJson(_map(json['driverDetails'])),
    );
  }
}

class DriverDetailsModel {
  final String name;
  final String phone;
  final String vehicleNumber;
  final String vehicleModel;
  final String assignedAt;
  final String status;
  final String liveLocationUrl;

  const DriverDetailsModel({
    required this.name,
    required this.phone,
    this.vehicleNumber = '',
    this.vehicleModel = '',
    this.assignedAt = '',
    this.status = '',
    this.liveLocationUrl = '',
  });

  factory DriverDetailsModel.fromJson(Map<String, dynamic> json) {
    return DriverDetailsModel(
      name: _str(json['name']),
      phone: _str(json['phone']),
      vehicleNumber: _str(json['vehicleNumber']),
      vehicleModel: _str(json['vehicleModel']),
      assignedAt: _str(json['assignedAt']),
      status: _str(json['status']),
      liveLocationUrl: _str(json['liveLocationUrl']),
    );
  }
}