import 'package:equatable/equatable.dart';

class ProjectSiteModel extends Equatable {
  final String siteName;
  final String amount;
  final bool isActive;

  const ProjectSiteModel({
    required this.siteName,
    required this.amount,
    required this.isActive,
  });

  @override
  List<Object?> get props => [siteName, amount, isActive];
}
