import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';

Widget projectCard(BuildContext context, {required ProjectSiteModel project}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(context.radius(22)),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .04),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(context.wp(2.5)),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.apartment_rounded,
                color: AppColors.primary,
                size: context.sp(22),
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.siteName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(17),
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            PopupMenuButton<String>(
              padding: EdgeInsets.zero,
              splashRadius: 18,
              iconSize: context.sp(20),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == "delete") {
                  context.read<ProjectsBloc>().add(
                    DeleteProjectSite(project.siteId),
                  );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: "delete",
                  height: context.hp(1),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: context.sp(15),
                      ),
                      SizedBox(width: context.wp(2)),
                      Text(
                        "Delete",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: context.sp(14),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        SizedBox(height: context.hp(2)),
        Container(
          padding: EdgeInsets.all(context.wp(3)),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: context.sp(20),
              ),

              SizedBox(width: context.wp(2.5)),

              Expanded(
                child: Text(
                  project.siteAddress,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: context.hp(1.5)),
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(.8),
              ),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.pin_drop_outlined,
                    size: context.sp(16),
                    color: Colors.orange,
                  ),

                  SizedBox(width: context.wp(1)),

                  Text(
                    project.pincode,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.orange.shade800,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(.8),
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.group_outlined,
                    size: context.sp(16),
                    color: AppColors.primary,
                  ),

                  SizedBox(width: context.wp(1.5)),

                  Text(
                    "${project.members} Members",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
