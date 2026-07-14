import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

class ProjectsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;

  final List<ProjectSiteModel> projects;

  final String? successMessage;
  final String? errorMessage;

  const ProjectsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.projects = const [],
    this.successMessage,
    this.errorMessage,
  });

  ProjectsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<ProjectSiteModel>? projects,
    String? successMessage,
    String? errorMessage,
    bool clearMessage = false,
  }) {
    return ProjectsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      projects: projects ?? this.projects,
      successMessage: clearMessage
          ? null
          : successMessage ?? this.successMessage,
      errorMessage: clearMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    projects,
    successMessage,
    errorMessage,
  ];
}
