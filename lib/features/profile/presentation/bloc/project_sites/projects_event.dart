import 'package:equatable/equatable.dart';

abstract class ProjectsEvent extends Equatable {
  const ProjectsEvent();

  @override
  List<Object?> get props => [];
}

class ProjectsLoaded extends ProjectsEvent {
  const ProjectsLoaded();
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

class RefreshProjects extends ProjectsEvent {
  const RefreshProjects();
}

class DeleteProjectSite extends ProjectsEvent {
  final String siteId;

  const DeleteProjectSite(this.siteId);

  @override
  List<Object?> get props => [siteId];
}
