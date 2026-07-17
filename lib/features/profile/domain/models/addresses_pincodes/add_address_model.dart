import 'package:equatable/equatable.dart';

class AddAddressModel extends Equatable {
  final String? siteId;
  final String mobileNo;
  final String address;
  final String landmark;
  final String city;
  final String state;
  final String pinCode;
  final String addressType;

  const AddAddressModel({
    this.siteId,
    required this.mobileNo,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pinCode,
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
      addressType: json['addressType']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (siteId != null) "siteId": siteId,
      "mobileNo": mobileNo,
      "address": address,
      "landmark": landmark,
      "city": city,
      "state": state,
      "pinCode": int.tryParse(pinCode) ?? 0,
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
    addressType,
  ];
}
