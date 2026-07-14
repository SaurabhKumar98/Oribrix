import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final String addressId;
  final String siteId;
  final String siteName;
  final String fullName;
  final String mobileNo;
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
      "addressId": addressId,
      "siteId": siteId,
      "siteName": siteName,
      "fullName": fullName,
      "mobileNo": mobileNo,
      "address": address,
      "landmark": landmark,
      "city": city,
      "state": state,
      "pinCode": pinCode,
      "addressType": addressType,
      "isSelect": isSelect,
    };
  }

  AddressModel copyWith({
    String? addressId,
    String? siteId,
    String? siteName,
    String? fullName,
    String? mobileNo,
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
    address,
    landmark,
    city,
    state,
    pinCode,
    addressType,
    isSelect,
  ];
}
