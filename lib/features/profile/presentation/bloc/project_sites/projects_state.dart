import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';

class ProjectsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;

  final List<ProjectSiteModel> projects;

  final ProjectsPaginationModel pagination;

  final ProjectSiteModel? selectedProject;

  final String? successMessage;
  final String? errorMessage;

  const ProjectsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.projects = const [],
    this.pagination = const ProjectsPaginationModel(
      page: 1,
      limit: 10,
      total: 0,
      totalPages: 0,
    ),
    this.selectedProject,
    this.successMessage,
    this.errorMessage,
  });

  ProjectsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<ProjectSiteModel>? projects,
    ProjectsPaginationModel? pagination,
    ProjectSiteModel? selectedProject,
    String? successMessage,
    String? errorMessage,
    bool clearSelectedProject = false,
    bool clearMessage = false,
  }) {
    return ProjectsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      projects: projects ?? this.projects,
      pagination: pagination ?? this.pagination,
      selectedProject: clearSelectedProject
          ? null
          : selectedProject ?? this.selectedProject,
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
    pagination,
    selectedProject,
    successMessage,
    errorMessage,
  ];
}
