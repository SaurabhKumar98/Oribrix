import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';

Widget projectCard(BuildContext context, {required ProjectSiteModel project}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(24)),
      boxShadow: [
        BoxShadow(
          color: context.appTheme.shadow,
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(context.wp(2.5)),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: .1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.apartment_rounded,
                color: context.appTheme.primary,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(18),
                      fontWeight: FontWeight.bold,
                      color: context.appTheme.black.withValues(alpha: .85),
                    ),
                  ),

                  SizedBox(height: context.hp(.8)),

                  Text(
                    project.siteAddress,
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(1)),

                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                          vertical: context.hp(.7),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.pin_drop_outlined,
                              size: context.sp(15),
                              color: Colors.orange,
                            ),
                            SizedBox(width: context.wp(1)),
                            Text(
                              project.pincode,
                              style: TextStyle(
                                fontSize: context.sp(12),
                                fontWeight: FontWeight.w600,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: context.wp(2)),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3),
                          vertical: context.hp(.7),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.primary.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.group_outlined,
                              size: context.sp(15),
                              color: context.appTheme.primary,
                            ),
                            SizedBox(width: context.wp(1)),
                            Text(
                              "${project.members} Members",
                              style: TextStyle(
                                fontSize: context.sp(12),
                                fontWeight: FontWeight.w700,
                                color: context.appTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        color: context.appTheme.error,
                        size: context.sp(16),
                      ),
                      SizedBox(width: context.wp(2)),
                      Text(
                        "Delete",
                        style: TextStyle(
                          color: context.appTheme.error,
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
      ],
    ),
  );
}
