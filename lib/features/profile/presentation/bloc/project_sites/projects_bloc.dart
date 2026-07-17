import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';

import 'projects_event.dart';
import 'projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  final ProjectsRepository repository;

  ProjectsBloc(this.repository) : super(const ProjectsState()) {
    on<ProjectsLoaded>(_loadProjects);
    on<RefreshProjects>(_loadProjects);

    on<AddProjectSite>(_addProjectSite);
    on<UpdateProjectSite>(_updateProjectSite);
    on<DeleteProjectSite>(_deleteProjectSite);

    on<ClearProjectMessage>(_clearMessage);
  }

  Future<void> _loadProjects(
    ProjectsEvent event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));

    try {
      final response = await repository.getProjects();

      emit(
        state.copyWith(
          isLoading: false,
          projects: response.data.sites,
          pagination: response.data.pagination,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _addProjectSite(
    AddProjectSite event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessage: true));

    try {
      final message = await repository.addProjectSite(
        siteName: event.siteName,
        siteAddress: event.siteAddress,
        pincode: event.pincode,
        members: event.members,
      );

      final response = await repository.getProjects();

      emit(
        state.copyWith(
          isSubmitting: false,
          projects: response.data.sites,
          pagination: response.data.pagination,
          successMessage: message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  Future<void> _updateProjectSite(
    UpdateProjectSite event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessage: true));

    try {
      final message = await repository.updateProjectSite(
        siteId: event.siteId,
        siteName: event.siteName,
        siteAddress: event.siteAddress,
        pincode: event.pincode,
        members: event.members,
      );

      final response = await repository.getProjects();

      emit(
        state.copyWith(
          isSubmitting: false,
          projects: response.data.sites,
          pagination: response.data.pagination,
          successMessage: message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  Future<void> _deleteProjectSite(
    DeleteProjectSite event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessage: true));

    try {
      final message = await repository.deleteProjectSite(event.siteId);

      final response = await repository.getProjects();

      emit(
        state.copyWith(
          isSubmitting: false,
          projects: response.data.sites,
          pagination: response.data.pagination,
          successMessage: message,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  void _clearMessage(ClearProjectMessage event, Emitter<ProjectsState> emit) {
    emit(state.copyWith(clearMessage: true));
  }
}
