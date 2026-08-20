import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';

import 'projects_event.dart';
import 'projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  final ProjectsRepository repository;

  ProjectsBloc(this.repository) : super(const ProjectsState()) {
    on<ProjectsLoaded>(_onInitialLoaded);
    on<RefreshProjects>(_onInitialLoaded);

    on<AddProjectSite>(_addProjectSite);
    on<UpdateProjectSite>(_updateProjectSite);
    on<DeleteProjectSite>(_deleteProjectSite);

    on<ClearProjectMessage>(_clearMessage);

    on<ProjectsAndSitesLoadMore>(_onLoadMore);
  }

  Future<void> _onInitialLoaded(
    ProjectsEvent event,
    Emitter<ProjectsState> emit,
  ) async {
    await _loadProjects(emit, page: 1, isInitialLoad: true);
  }

  Future<void> _loadProjects(
    Emitter<ProjectsState> emit, {
    required int page,
    required bool isInitialLoad,
  }) async {
    try {
      if (isInitialLoad) {
        emit(state.copyWith(isLoading: true, clearMessage: true));
      } else {
        emit(state.copyWith(isPaginationLoading: true, clearMessage: true));
      }

      final response = await repository.getProjects(page: page);

      final newData = response.data.sites;

      final pagination = response.data.pagination;

      final bool hasMore = pagination.page < pagination.totalPages;

      if (isInitialLoad) {
        emit(
          state.copyWith(
            isLoading: false,
            projects: newData,
            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            clearMessage: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            isLoading: false,

            projects: [...state.projects, ...newData],

            page: page,
            hasMore: hasMore,
            isPaginationLoading: false,
            clearMessage: true,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          isPaginationLoading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoadMore(
    ProjectsAndSitesLoadMore event,
    Emitter<ProjectsState> emit,
  ) async {
    if (state.isPaginationLoading || !state.hasMore) {
      return;
    }

    final nextPage = state.page + 1;

    await _loadProjects(emit, page: nextPage, isInitialLoad: false);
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

      await _loadProjects(emit, page: 1, isInitialLoad: true);

      emit(state.copyWith(isSubmitting: false, successMessage: message));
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

      await _loadProjects(emit, page: 1, isInitialLoad: true);

      emit(state.copyWith(isSubmitting: false, successMessage: message));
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

      await _loadProjects(emit, page: 1, isInitialLoad: true);

      emit(state.copyWith(isSubmitting: false, successMessage: message));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }

  void _clearMessage(ClearProjectMessage event, Emitter<ProjectsState> emit) {
    emit(state.copyWith(clearMessage: true));
  }
}
