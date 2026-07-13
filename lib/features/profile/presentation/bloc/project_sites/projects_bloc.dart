import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_state.dart';

class ProjectsBloc extends Bloc<ProjectsEvent, ProjectsState> {
  final ProjectsRepository repository;

  ProjectsBloc(this.repository) : super(const ProjectsState()) {
    on<ProjectsLoaded>(_onProjectsLoaded);
  }

  Future<void> _onProjectsLoaded(
    ProjectsLoaded event,
    Emitter<ProjectsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final projects = await repository.getProjects();

    emit(state.copyWith(isLoading: false, projects: projects));
  }
}
