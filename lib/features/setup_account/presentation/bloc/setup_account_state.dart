import 'package:equatable/equatable.dart';
import 'package:housizy/features/setup_account/domain/models/site_model.dart';

class SetupAccountState extends Equatable {
  final bool isLoading;

  final String role;
  final String companyName;
  final String gstin;

  final List<SiteModel> sites;

  final String team;

  final String? successMessage;
  final String? errorMessage;

  const SetupAccountState({
    this.isLoading = false,
    this.role = 'Contractor',
    this.companyName = '',
    this.gstin = '',
    this.sites = const [SiteModel()],
    this.team = '',
    this.successMessage,
    this.errorMessage,
  });

  SetupAccountState copyWith({
    bool? isLoading,
    String? role,
    String? companyName,
    String? gstin,
    List<SiteModel>? sites,
    String? team,
    String? successMessage,
    String? errorMessage,
  }) {
    return SetupAccountState(
      isLoading: isLoading ?? this.isLoading,
      role: role ?? this.role,
      companyName: companyName ?? this.companyName,
      gstin: gstin ?? this.gstin,
      sites: sites ?? this.sites,
      team: team ?? this.team,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    role,
    companyName,
    gstin,
    sites,
    team,
    successMessage,
    errorMessage,
  ];
}
