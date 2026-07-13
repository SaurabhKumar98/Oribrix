import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

class ProjectsState extends Equatable {
  final bool isLoading;
  final List<ProjectSiteModel> projects;

  const ProjectsState({this.isLoading = false, this.projects = const []});

  ProjectsState copyWith({bool? isLoading, List<ProjectSiteModel>? projects}) {
    return ProjectsState(
      isLoading: isLoading ?? this.isLoading,
      projects: projects ?? this.projects,
    );
  }

  @override
  List<Object?> get props => [isLoading, projects];
}
