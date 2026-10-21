import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_event.dart';

Widget projectCard(BuildContext context, {required ProjectSiteModel project}) {
  final theme = context.appTheme;

  Widget chip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.8),
        vertical: context.hp(0.6),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: context.sp(14), color: color),
          SizedBox(width: context.wp(1.2)),
          Text(
            text,
            style: TextStyle(
              fontSize: context.sp(11.5),
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(18)),
      border: Border.all(color: theme.border, width: 0.8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: context.wp(11),
              height: context.wp(11),
              decoration: BoxDecoration(
                color: theme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radius(12)),
              ),
              child: Icon(
                Icons.apartment_rounded,
                color: theme.primary,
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
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.w800,
                      color: theme.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.hp(0.5)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: context.hp(0.15)),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: context.sp(14),
                          color: theme.textSecondary,
                        ),
                      ),
                      SizedBox(width: context.wp(1)),
                      Expanded(
                        child: Text(
                          project.siteAddress,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(12.5),
                            height: 1.3,
                            color: theme.textSecondary,
                          ),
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
              icon: Icon(Icons.more_vert_rounded, color: theme.textSecondary),
              onSelected: (value) {
                if (value == 'delete') {
                  context.read<ProjectsBloc>().add(
                    DeleteProjectSite(project.siteId),
                  );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        color: theme.error,
                        size: context.sp(18),
                      ),
                      SizedBox(width: context.wp(2)),
                      Text(
                        'Delete',
                        style: TextStyle(
                          color: theme.error,
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: context.hp(1.4)),
        Divider(height: 0.5, thickness: 0.5, color: theme.border),
        SizedBox(height: context.hp(1.4)),
        Wrap(
          spacing: context.wp(2),
          runSpacing: context.hp(0.8),
          children: [
            chip(
              icon: Icons.pin_drop_outlined,
              text: project.pincode,
              color: theme.warning,
            ),
            chip(
              icon: Icons.group_outlined,
              text: '${project.members} Members',
              color: theme.primary,
            ),
          ],
        ),
      ],
    ),
  );
}