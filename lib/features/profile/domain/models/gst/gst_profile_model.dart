import 'package:equatable/equatable.dart';

class GstProfileModel extends Equatable {
  final String companyName;
  final String gstin;
  final String pan;
  final String state;
  final String billingAddress;

  const GstProfileModel({
    required this.companyName,
    required this.gstin,
    required this.pan,
    required this.state,
    required this.billingAddress,
  });

  @override
  List<Object?> get props => [companyName, gstin, pan, state, billingAddress];
}
