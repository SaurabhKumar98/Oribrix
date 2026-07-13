import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_state.dart';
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

class _ProjectsAndSitesView extends StatelessWidget {
  const _ProjectsAndSitesView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProjectsBloc, ProjectsState>(
      builder: (context, state) {
        return SafeArea(
          top: false,
          child: Scaffold(
            backgroundColor: const Color(0xFFF8F8F8),
          
            appBar: AppAppBar(title: "Projects & Sites"),
          
            body: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(1),
                    ),
                    children: [
                      ...state.projects.map(
                        (project) => Padding(
                          padding: EdgeInsets.only(bottom: context.hp(1.5)),
                          child: _projectCard(
                            context,
                            site: project.siteName,
                            amount: project.amount,
                            active: project.isActive,
                          ),
                        ),
                      ),
          
                      GestureDetector(
                        onTap: () {
                          showAddSiteBottomsheet(context);
                        },
                        child: Container(
                          height: context.hp(7),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(
                              context.radius(18),
                            ),
                            border: Border.all(color: const Color(0xFFE2E2E2)),
                          ),
                          child: Center(
                            child: Text(
                              '+ Add new site',
                              style: TextStyle(
                                fontSize: context.sp(16),
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
          
                      SizedBox(height: context.hp(3)),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _projectCard(
    BuildContext context, {
    required String site,
    required String amount,
    required bool active,
  }) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            site,
            style: TextStyle(
              fontSize: context.sp(17),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1D1D1D),
            ),
          ),

          SizedBox(height: context.hp(0.5)),

          Text(
            amount,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7A7A7A),
            ),
          ),

          SizedBox(height: context.hp(1.2)),

          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(0.7),
            ),
            decoration: BoxDecoration(
              color: active ? const Color(0xFFEFFFF2) : const Color(0xFFF2F2F2),
              borderRadius: BorderRadius.circular(context.radius(30)),
            ),
            child: Text(
              active ? 'Active' : 'Paused',
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w700,
                color: active
                    ? const Color(0xFF1F9D55)
                    : const Color(0xFF707070),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
