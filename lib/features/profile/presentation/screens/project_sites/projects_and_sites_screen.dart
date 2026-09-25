import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_state.dart';
import 'package:housizy/features/profile/presentation/widgets/projects_sites/project_card.dart';
import 'package:housizy/features/profile/presentation/widgets/projects_sites/show_add_site_bottomsheet.dart';

class ProjectsAndSitesScreen extends StatelessWidget {
  const ProjectsAndSitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProjectsBloc(sl<ProjectsRepository>())..add(const ProjectsLoaded()),
      child: const _ProjectsAndSitesView(),
    );
  }
}

class _ProjectsAndSitesView extends StatefulWidget {
  const _ProjectsAndSitesView();

  @override
  State<_ProjectsAndSitesView> createState() => _ProjectsAndSitesViewState();
}

class _ProjectsAndSitesViewState extends State<_ProjectsAndSitesView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<ProjectsBloc>();
      final state = bloc.state;

      if (!state.isLoading && !state.isPaginationLoading && state.hasMore) {
        bloc.add(const ProjectsAndSitesLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProjectsBloc, ProjectsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          AppToast.success(context, state.successMessage!);

          context.read<ProjectsBloc>().add(const ClearProjectMessage());
        }

        if (state.errorMessage != null) {
          AppToast.error(context, state.errorMessage!);

          context.read<ProjectsBloc>().add(const ClearProjectMessage());
        }
      },
      builder: (context, state) {
        return Stack(
          children: [
            SafeArea(
              top: false,
              child: Scaffold(
                backgroundColor: context.appTheme.background,
                appBar: AppAppBar(title: "Projects & Sites"),

                body: state.isLoading
                    ? const SizedBox.shrink()
                    : state.projects.isEmpty
                    ? _emptyView(context)
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<ProjectsBloc>().add(
                            const RefreshProjects(),
                          );
                        },
                        child: ListView.separated(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(4),
                            vertical: context.hp(2),
                          ),
                          itemCount:
                              state.projects.length +
                              (state.isPaginationLoading ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              SizedBox(height: context.hp(1.5)),
                          itemBuilder: (_, index) {
                            if (index == state.projects.length) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: context.hp(2),
                                ),
                                child: Center(
                                  child: SizedBox(
                                    height: context.wp(6),
                                    width: context.wp(6),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: context.appTheme.primary,
                                    ),
                                  ),
                                ),
                              );
                            }
                            final project = state.projects[index];

                            return projectCard(context, project: project);
                          },
                        ),
                      ),

                bottomNavigationBar: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.wp(2),
                      context.hp(1),
                      context.wp(2),
                      context.hp(1),
                    ),
                    child: SizedBox(
                      height: context.hp(6),
                      child: ElevatedButton.icon(
                        icon: state.isSubmitting
                            ? SizedBox(
                                width: context.sp(18),
                                height: context.sp(18),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: context.appTheme.white,
                                ),
                              )
                            : Icon(
                                Icons.add,
                                color: context.appTheme.white,
                                size: context.sp(24),
                              ),
                        label: Text(
                          state.isSubmitting ? "Adding..." : "Add New Site",
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.white,
                          ),
                        ),
                        onPressed: state.isSubmitting
                            ? null
                            : () {
                                showAddSiteBottomsheet(
                                  context,
                                  bloc: context.read<ProjectsBloc>(),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appTheme.primary,
                          foregroundColor: context.appTheme.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(18),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (state.isLoading || state.isSubmitting)
              Positioned.fill(
                child: ColoredBox(
                  color: context.appTheme.black.withValues(alpha: 0.26),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _emptyView(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<ProjectsBloc>().add(const RefreshProjects());
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: context.hp(20)),

          Icon(
            Icons.location_city_outlined,
            size: context.sp(72),
            color: Colors.grey.shade400,
          ),

          SizedBox(height: context.hp(2)),

          Center(
            child: Text(
              "No Sites Found",
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w700,
                color: context.appTheme.black.withValues(alpha: 0.87),
              ),
            ),
          ),

          SizedBox(height: context.hp(1)),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
            child: Text(
              "Tap the button below to create your first site.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(14),
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
