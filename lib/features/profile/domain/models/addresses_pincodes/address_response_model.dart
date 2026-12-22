import 'package:equatable/equatable.dart';

class AddressResponseModel extends Equatable {
  final bool success;
  final String message;
  final AddressDataModel data;

  const AddressResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory AddressResponseModel.fromJson(Map<String, dynamic> json) {
    return AddressResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: AddressDataModel.fromJson(
        json['data'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data.toJson()};
  }

  @override
  List<Object?> get props => [success, message, data];
}

class AddressDataModel extends Equatable {
  final List<AddressModel> addresses;
  final AddressPaginationModel pagination;

  const AddressDataModel({required this.addresses, required this.pagination});

  factory AddressDataModel.fromJson(Map<String, dynamic> json) {
    return AddressDataModel(
      addresses: (json['addresses'] as List<dynamic>? ?? [])
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: AddressPaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addresses': addresses.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [addresses, pagination];
}

class AddressModel extends Equatable {
  final String addressId;
  final String siteId;
  final String siteName;
  final String fullName;
  final String mobileNo;
  final String alternateMobileNo;
  final bool recipientDetailsComplete;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final int pinCode;
  final String addressType;
  final bool isSelect;

  const AddressModel({
    required this.addressId,
    required this.siteId,
    required this.siteName,
    required this.fullName,
    required this.mobileNo,
    this.alternateMobileNo = '',
    this.recipientDetailsComplete = false,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.addressType,
    required this.isSelect,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      addressId: json['addressId']?.toString() ?? '',
      siteId: json['siteId']?.toString() ?? '',
      siteName: json['siteName']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
      alternateMobileNo: json['alternateMobileNo']?.toString() ?? '',
      recipientDetailsComplete: _recipientComplete(json),
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pinCode: json['pinCode'] is int
          ? json['pinCode']
          : int.tryParse(json['pinCode'].toString()) ?? 0,
      addressType: json['addressType']?.toString() ?? '',
      isSelect: json['isSelect'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'siteId': siteId,
      'siteName': siteName,
      'fullName': fullName,
      'mobileNo': mobileNo,
      'alternateMobileNo': alternateMobileNo,
      'recipientDetailsComplete': recipientDetailsComplete,
      'address': address,
      'landmark': landmark,
      'city': city,
      'state': state,
      'pinCode': pinCode,
      'addressType': addressType,
      'isSelect': isSelect,
    };
  }

  AddressModel copyWith({
    String? addressId,
    String? siteId,
    String? siteName,
    String? fullName,
    String? mobileNo,
    String? alternateMobileNo,
    bool? recipientDetailsComplete,
    String? address,
    String? landmark,
    String? city,
    String? state,
    int? pinCode,
    String? addressType,
    bool? isSelect,
  }) {
    return AddressModel(
      addressId: addressId ?? this.addressId,
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      fullName: fullName ?? this.fullName,
      mobileNo: mobileNo ?? this.mobileNo,
      alternateMobileNo: alternateMobileNo ?? this.alternateMobileNo,
      recipientDetailsComplete:
          recipientDetailsComplete ?? this.recipientDetailsComplete,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      addressType: addressType ?? this.addressType,
      isSelect: isSelect ?? this.isSelect,
    );
  }

  @override
  List<Object?> get props => [
    addressId,
    siteId,
    siteName,
    fullName,
    mobileNo,
    alternateMobileNo,
    recipientDetailsComplete,
    address,
    landmark,
    city,
    state,
    pinCode,
    addressType,
    isSelect,
  ];
}

class AddressPaginationModel extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const AddressPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory AddressPaginationModel.fromJson(Map<String, dynamic> json) {
    return AddressPaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}

bool _recipientComplete(Map<String, dynamic> json) {
  final raw = json['recipientDetailsComplete'];
  if (raw is bool) return raw;
  final name = json['fullName']?.toString().trim() ?? '';
  final mobile = json['mobileNo']?.toString().trim() ?? '';
  return name.isNotEmpty && RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile);
}
