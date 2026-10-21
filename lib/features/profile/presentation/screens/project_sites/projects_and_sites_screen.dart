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
        final theme = context.appTheme;

        return Stack(
          fit: StackFit.expand,
          children: [
            Scaffold(
              backgroundColor: theme.background,
              appBar: AppAppBar(title: 'Projects & Sites'),
              body: state.isLoading
                  ? const SizedBox.shrink()
                  : state.projects.isEmpty
                  ? _emptyView(context)
                  : RefreshIndicator(
                      color: theme.primary,
                      onRefresh: () async {
                        context.read<ProjectsBloc>().add(
                          const RefreshProjects(),
                        );
                      },
                      child: ListView.separated(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          context.wp(4),
                          context.hp(1.5),
                          context.wp(4),
                          context.hp(3),
                        ),
                        itemCount:
                            state.projects.length +
                            1 +
                            (state.isPaginationLoading ? 1 : 0),
                        separatorBuilder: (_, __) =>
                            SizedBox(height: context.hp(1.4)),
                        itemBuilder: (_, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(left: context.wp(1)),
                              child: Text(
                                '${state.projects.length} ${state.projects.length == 1 ? 'site' : 'sites'}',
                                style: TextStyle(
                                  fontSize: context.sp(13),
                                  fontWeight: FontWeight.w700,
                                  color: theme.textSecondary,
                                ),
                              ),
                            );
                          }

                          if (index == state.projects.length + 1) {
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
                                    color: theme.primary,
                                  ),
                                ),
                              ),
                            );
                          }

                          final project = state.projects[index - 1];

                          return projectCard(context, project: project);
                        },
                      ),
                    ),
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: theme.white,
                  border: Border(
                    top: BorderSide(color: theme.border, width: 0.8),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(1.2),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: context.hp(6.2),
                      child: ElevatedButton.icon(
                        icon: state.isSubmitting
                            ? SizedBox(
                                width: context.sp(18),
                                height: context.sp(18),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.white,
                                ),
                              )
                            : Icon(Icons.add_rounded, size: context.sp(22)),
                        label: Text(
                          state.isSubmitting ? 'Adding...' : 'Add New Site',
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w700,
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
                          backgroundColor: theme.primary,
                          foregroundColor: theme.white,
                          disabledBackgroundColor: theme.primary.withValues(
                            alpha: 0.5,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(14),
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
                  color: theme.black.withValues(alpha: 0.26),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _emptyView(BuildContext context) {
    final theme = context.appTheme;

    return RefreshIndicator(
      color: theme.primary,
      onRefresh: () async {
        context.read<ProjectsBloc>().add(const RefreshProjects());
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: context.hp(18)),
          Center(
            child: Container(
              width: context.wp(26),
              height: context.wp(26),
              decoration: BoxDecoration(
                color: theme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_city_rounded,
                size: context.sp(44),
                color: theme.primary,
              ),
            ),
          ),
          SizedBox(height: context.hp(2.5)),
          Center(
            child: Text(
              'No sites yet',
              style: TextStyle(
                fontSize: context.sp(19),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
          ),
          SizedBox(height: context.hp(1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(12)),
            child: Text(
              'Tap "Add New Site" below to create your first site.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13.5),
                height: 1.4,
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}