import 'package:equatable/equatable.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';

class ProjectsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;

  final List<ProjectSiteModel> projects;

  final ProjectSiteModel? selectedProject;

  final String? successMessage;
  final String? errorMessage;

  final int page;
  final bool hasMore;
  final bool isPaginationLoading;

  const ProjectsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.projects = const [],

    this.selectedProject,
    this.successMessage,
    this.errorMessage,

    this.page = 1,
    this.hasMore = true,
    this.isPaginationLoading = false,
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

    int? page,
    bool? hasMore,
    bool? isPaginationLoading,
  }) {
    return ProjectsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      projects: projects ?? this.projects,

      selectedProject: clearSelectedProject
          ? null
          : selectedProject ?? this.selectedProject,
      successMessage: clearMessage
          ? null
          : successMessage ?? this.successMessage,
      errorMessage: clearMessage ? null : errorMessage ?? this.errorMessage,

      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isPaginationLoading: isPaginationLoading ?? this.isPaginationLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    projects,
    selectedProject,
    successMessage,
    errorMessage,

    page,
    hasMore,
    isPaginationLoading,
  ];
}
