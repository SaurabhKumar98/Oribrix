import 'package:equatable/equatable.dart';

class SubmitRmcLeadRequest extends Equatable {
  final String listingId;
  final String submissionId;
  final Object grade;
  final num quantity;
  final Object pump;
  final String pourDate;
  final String name;
  final String mobile;
  final String siteAddress;

  const SubmitRmcLeadRequest({
    required this.listingId,
    required this.submissionId,
    required this.grade,
    required this.quantity,
    required this.pump,
    required this.pourDate,
    required this.name,
    required this.mobile,
    required this.siteAddress,
  });

  Map<String, dynamic> toJson() {
    return {
      'listingId': listingId,
      'submissionId': submissionId,
      'grade': grade,
      'quantity': quantity,
      'pump': pump,
      'pourDate': pourDate,
      'contact': {'name': name, 'mobile': mobile, 'siteAddress': siteAddress},
    };
  }

  @override
  List<Object?> get props => [
    listingId,
    submissionId,
    grade,
    quantity,
    pump,
    pourDate,
    name,
    mobile,
    siteAddress,
  ];
}
