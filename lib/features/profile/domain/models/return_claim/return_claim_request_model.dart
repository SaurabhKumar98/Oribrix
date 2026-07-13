import 'package:equatable/equatable.dart';

class ReturnClaimRequestModel extends Equatable {
  final String claimType;
  final String description;

  const ReturnClaimRequestModel({
    required this.claimType,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {'claim_type': claimType, 'description': description};
  }

  @override
  List<Object?> get props => [claimType, description];
}
