import 'package:equatable/equatable.dart';

abstract class ProjectsEvent extends Equatable {
  const ProjectsEvent();

  @override
  List<Object?> get props => [];
}

class ProjectsLoaded extends ProjectsEvent {
  const ProjectsLoaded();
}

class RefreshProjects extends ProjectsEvent {
  const RefreshProjects();
}

class AddProjectSite extends ProjectsEvent {
  final String siteName;
  final String siteAddress;
  final String pincode;
  final List<String> members;

  const AddProjectSite({
    required this.siteName,
    required this.siteAddress,
    required this.pincode,
    required this.members,
  });

  @override
  List<Object?> get props => [siteName, siteAddress, pincode, members];
}

class UpdateProjectSite extends ProjectsEvent {
  final String siteId;
  final String siteName;
  final String siteAddress;
  final String pincode;
  final List<String> members;

  const UpdateProjectSite({
    required this.siteId,
    required this.siteName,
    required this.siteAddress,
    required this.pincode,
    required this.members,
  });

  @override
  List<Object?> get props => [siteId, siteName, siteAddress, pincode, members];
}

class DeleteProjectSite extends ProjectsEvent {
  final String siteId;

  const DeleteProjectSite(this.siteId);

  @override
  List<Object?> get props => [siteId];
}

class ClearProjectMessage extends ProjectsEvent {
  const ClearProjectMessage();
}

class ProjectsAndSitesLoadMore extends ProjectsEvent {
  const ProjectsAndSitesLoadMore();
}
