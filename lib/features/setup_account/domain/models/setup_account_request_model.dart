import 'package:equatable/equatable.dart';
import 'package:housizy/features/setup_account/domain/models/site_model.dart';

class SetupAccountRequestModel extends Equatable {
  final String role;
  final String companyName;
  final String gstin;
  final String team;
  final List<SiteModel> sites;

  const SetupAccountRequestModel({
    required this.role,
    required this.companyName,
    required this.gstin,
    required this.team,
    required this.sites,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'company_name': companyName,
      'gstin': gstin,
      'team': team,
      'sites': sites.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [role, companyName, gstin, team, sites];
}
