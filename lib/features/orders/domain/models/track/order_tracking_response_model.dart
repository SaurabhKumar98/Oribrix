import 'package:flutter/foundation.dart';

double _toDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim()) ?? 0;
}

/// Accept latitude/longitude under common API shapes, including GeoJSON
/// `location.coordinates` of `[lng, lat]`.
double _latFrom(Map<String, dynamic> json) => _coordFrom(json, latitude: true);

double _lngFrom(Map<String, dynamic> json) => _coordFrom(json, latitude: false);

double _coordFrom(Map<String, dynamic> json, {required bool latitude}) {
  double fromMap(Map<String, dynamic> source) {
    final direct = latitude
        ? _toDouble(source['latitude'] ?? source['lat'])
        : _toDouble(
            source['longitude'] ??
                source['lng'] ??
                source['lon'] ??
                source['long'],
          );
    if (direct != 0) return direct;

    final coords = source['coordinates'];
    if (coords is List && coords.length >= 2) {
      // GeoJSON is [longitude, latitude].
      return _toDouble(latitude ? coords[1] : coords[0]);
    }
    if (coords is Map) {
      return fromMap(Map<String, dynamic>.from(coords));
    }
    return 0;
  }

  for (final key in const [
    'location',
    'geo',
    'position',
    'coordinates',
    'address',
  ]) {
    final value = json[key];
    if (value is Map) {
      final nested = fromMap(Map<String, dynamic>.from(value));
      if (nested != 0) return nested;
    } else if (value is List && value.length >= 2) {
      return _toDouble(latitude ? value[1] : value[0]);
    }
  }

  return fromMap(json);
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
  final String trackingType;
  final bool isReturn;
  final List<TrackingTimelineModel> trackingTimeline;
  final WarehouseModel? warehouse;
  final DestinationModel? destination;
  final DestinationModel? origin;
  final DestinationModel? userLocation;
  final DestinationModel? apiDestination;
  final LogisticsModel? logistics;
  final List<ShipmentModel> shipments;
  final String expressStatus;

  const OrderTrackingModel({
    required this.orderId,
    required this.currentStatus,
    required this.estimatedDelivery,
    this.trackingType = '',
    this.isReturn = false,
    this.expressStatus = '',
    required this.trackingTimeline,
    this.warehouse,
    this.destination,
    this.origin,
    this.userLocation,
    this.apiDestination,
    this.logistics,
    this.shipments = const [],
  });

  bool get isReturnTrip =>
      isReturn || trackingType.trim().toUpperCase() == 'RETURN';

  factory OrderTrackingModel.fromJson(Map<String, dynamic> json) {
    final trackingType = _str(json['trackingType']);
    final isReturn =
        json['isReturn'] == true || trackingType.toUpperCase() == 'RETURN';

    return OrderTrackingModel(
      orderId: _str(json['orderId']),
      currentStatus: _str(json['currentStatus']),
      estimatedDelivery: _str(json['estimatedDelivery']),
      trackingType: trackingType,
      isReturn: isReturn,
      origin: json['origin'] is Map
          ? DestinationModel.fromJson(_map(json['origin']))
          : null,
      userLocation: json['userLocation'] is Map
          ? DestinationModel.fromJson(_map(json['userLocation']))
          : null,
      apiDestination: json['destination'] is Map
          ? DestinationModel.fromJson(_map(json['destination']))
          : null,
      trackingTimeline: (json['trackingTimeline'] as List? ?? [])
          .map((e) => TrackingTimelineModel.fromJson(_map(e)))
          .toList(),
      warehouse: json['warehouse'] == null
          ? null
          : WarehouseModel.fromJson(_map(json['warehouse'])),
      destination: () {
        final destination = json['destination'];
        final userLocation = json['userLocation'];
        final hasDestination = destination is Map;
        final hasUserLocation = userLocation is Map;

        debugPrint(
          '🗺️ [PARSE] destination key present=$hasDestination, '
          'userLocation key present=$hasUserLocation',
        );

        final deliveryAddress = json['deliveryAddress'];
        final shippingAddress = json['shippingAddress'];
        final hasDeliveryAddress = deliveryAddress is Map;
        final hasShippingAddress = shippingAddress is Map;

        if (!hasDestination &&
            !hasUserLocation &&
            !hasDeliveryAddress &&
            !hasShippingAddress) {
          debugPrint(
            '🗺️ [PARSE] ❌ destination address missing because '
            'destination, userLocation, and delivery address are null',
          );
          return null;
        }

        final source = hasDestination
            ? 'destination'
            : hasUserLocation
            ? 'userLocation'
            : hasDeliveryAddress
            ? 'deliveryAddress'
            : 'shippingAddress';
        final raw = _map(
          (hasDestination ? destination : null) ??
              (hasUserLocation ? userLocation : null) ??
              (hasDeliveryAddress ? deliveryAddress : null) ??
              (hasShippingAddress ? shippingAddress : null),
        );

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
      expressStatus: _str(json['expressStatus']),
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
  final double? codAmount;
  final String expressStatus;
  final String awbNumber;

  const ShipmentModel({
    required this.id,
    required this.status,
    required this.estimatedDelivery,
    required this.items,
    required this.trackingTimeline,
    this.warehouse,
    this.logistics,
    this.codAmount,
    this.expressStatus = '',
    this.awbNumber = '',
  });

  factory ShipmentModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['products'];
    final rawTimeline = json['trackingTimeline'] ?? json['timeline'];

    return ShipmentModel(
      id: _str(json['_id'] ?? json['shipmentId'] ?? json['id']),
      status: _str(json['status'] ?? json['currentStatus']),
      estimatedDelivery: _str(
        json['estimatedDelivery'] ?? json['eta'] ?? json['etaLabel'],
      ),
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
      codAmount: (json['codAmount'] as num?)?.toDouble(),
      expressStatus: _str(json['expressStatus']),
      awbNumber: _str(json['awbNumber'] ?? json['awb']),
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
  final String status;

  const ShipmentItemModel({
    required this.productId,
    required this.name,
    required this.image,
    required this.quantity,
    required this.price,
    this.unitPrice = 0,
    this.totalAmount = 0,
    this.tax = 0,
    this.status = '',
  });

  double get lineTotal {
    if (totalAmount > 0) {
      return totalAmount;
    }

    return price;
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
      price: _toDouble(json['price']),
      unitPrice: _toDouble(json['price'] ?? json['unitPrice']),
      totalAmount: _toDouble(json['totalAmount']),
      tax: _toDouble(json['itemTax'] ?? json['tax'] ?? json['gst']),
      status: _str(
        json['itemStatus'] ?? json['status'] ?? json['currentStatus'],
      ),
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
  /// The tracking `address` already includes city, state, and pin.
  String get displayAddress {
    final rawAddress = address.trim();
    if (rawAddress.isNotEmpty) return rawAddress;

    final parts = <String>[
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
      debugPrint('🗺️ [DEST] displayAddress fallback to fullName="$fullName"');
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
      driverDetails: json['driverDetails'] is Map
          ? DriverDetailsModel.fromJson(_map(json['driverDetails']))
          : json['driver'] is Map
          ? DriverDetailsModel.fromJson(_map(json['driver']))
          : null,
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
