import 'package:equatable/equatable.dart';

class AddAddressModel extends Equatable {
  final String fullName;

  final String mobile;

  final String address;

  final String landmark;

  final String city;

  final String state;

  final String pincode;

  final String type;

  const AddAddressModel({
    required this.fullName,
    required this.mobile,
    required this.address,
    required this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.type,
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'mobile': mobile,
      'address': address,
      'landmark': landmark,
      'city': city,
      'state': state,
      'pincode': pincode,
      'type': type,
    };
  }

  @override
  List<Object?> get props => [
    fullName,
    mobile,
    address,
    landmark,
    city,
    state,
    pincode,
    type,
  ];
}
