import 'package:equatable/equatable.dart';

class AddAddressModel extends Equatable {
  final String? siteId;
  final String fullName;
  final String mobileNo;
  final String alternateMobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pinCode;
  final double lattitude;
  final double longtitude;
  final String addressType;

  /// When true, an empty site is sent as "" so an edit can clear a saved site.
  final bool clearSiteWhenEmpty;

  const AddAddressModel({
    this.siteId,
    required this.fullName,
    required this.mobileNo,
    this.alternateMobileNo = '',
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
    required this.lattitude,
    required this.longtitude,
    required this.addressType,
    this.clearSiteWhenEmpty = false,
  });

  factory AddAddressModel.fromJson(Map<String, dynamic> json) {
    return AddAddressModel(
      siteId: json['siteId']?.toString(),
      fullName: json['fullName']?.toString() ?? '',
      mobileNo: json['mobileNo']?.toString() ?? '',
      alternateMobileNo: json['alternateMobileNo']?.toString() ?? '',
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
    final hasSite = normalizedSiteId != null && normalizedSiteId.isNotEmpty;
    return {
      // Omitted on create so the backend does not attach a default site.
      // Sent as "" on edit when the user chose "No site", so the old site clears.
      if (hasSite) "siteId": normalizedSiteId,
      if (!hasSite && clearSiteWhenEmpty) "siteId": "",
      "fullName": fullName.trim(),
      "mobileNo": mobileNo.trim(),
      "alternateMobileNo": alternateMobileNo.trim(),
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
    fullName,
    mobileNo,
    alternateMobileNo,
    address,
    landmark,
    city,
    state,
    pinCode,
    lattitude,
    longtitude,
    addressType,
    clearSiteWhenEmpty,
  ];
}
