import 'package:equatable/equatable.dart';

abstract class SetupAccountEvent extends Equatable {
  const SetupAccountEvent();

  @override
  List<Object?> get props => [];
}

class RoleChanged extends SetupAccountEvent {
  final String role;

  const RoleChanged(this.role);

  @override
  List<Object?> get props => [role];
}

class CompanyChanged extends SetupAccountEvent {
  final String value;

  const CompanyChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class GstChanged extends SetupAccountEvent {
  final String value;

  const GstChanged(this.value);

  @override
  List<Object?> get props => [value];
}

class SiteNameChanged extends SetupAccountEvent {
  final int index;
  final String value;

  const SiteNameChanged(this.index, this.value);

  @override
  List<Object?> get props => [index, value];
}

class SiteLocationChanged extends SetupAccountEvent {
  final int index;
  final String value;

  const SiteLocationChanged(this.index, this.value);

  @override
  List<Object?> get props => [index, value];
}

class SitePincodeChanged extends SetupAccountEvent {
  final int index;
  final String value;

  const SitePincodeChanged(this.index, this.value);

  @override
  List<Object?> get props => [index, value];
}

class AddSitePressed extends SetupAccountEvent {
  const AddSitePressed();
}

class RemoveSitePressed extends SetupAccountEvent {
  final int index;

  const RemoveSitePressed(this.index);

  @override
  List<Object?> get props => [index];
}

class SetupAccountSubmitted extends SetupAccountEvent {
  const SetupAccountSubmitted();
}

final class TeamChanged extends SetupAccountEvent {
  final String value;

  const TeamChanged(this.value);

  @override
  List<Object> get props => [value];
}
