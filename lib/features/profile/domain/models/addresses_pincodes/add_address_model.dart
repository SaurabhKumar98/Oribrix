import 'package:equatable/equatable.dart';

class AddAddressModel extends Equatable {
  final String? siteId;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pinCode;
  final double lattitude;
  final double longtitude;
  final String addressType;

  const AddAddressModel({
    this.siteId,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.lattitude,
    required this.longtitude,
    required this.addressType,
  });

  factory AddAddressModel.fromJson(Map<String, dynamic> json) {
    return AddAddressModel(
      siteId: json['siteId']?.toString(),
      mobileNo: json['mobileNo']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      landmark: json['landmark']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ?? '',
      lattitude: json['latitude'] != null
          ? double.parse(json['latitude'].toString())
          : 0.0,
      longtitude: json['longitude'] != null
          ? double.parse(json['longitude'].toString())
          : 0.0,
      addressType: json['addressType']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    final normalizedSiteId = siteId?.trim();
    return {
      // Only include when user actually selected a site (optional).
      if (normalizedSiteId != null && normalizedSiteId.isNotEmpty)
        "siteId": normalizedSiteId,
      "mobileNo": mobileNo,
      "address": address,
      "landmark": landmark,
      "city": city,
      "state": state,
      "pinCode": int.tryParse(pinCode) ?? 0,
      "latitude": lattitude,
      "longitude": longtitude,
      "addressType": addressType,
    };
  }

  @override
  List<Object?> get props => [
    siteId,
    mobileNo,
    address,
    landmark,
    city,
    state,
    pinCode,
    lattitude,
    longtitude,
    addressType,
  ];
}
