import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/url_launcher.dart';

Widget gstDocumentTile(
  BuildContext context,
  String document,
  String name, {
  bool isLast = false,
}) {
  final hasDocument = document.trim().isNotEmpty;

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(5),
      vertical: context.hp(2),
    ),
    decoration: BoxDecoration(
      border: isLast
          ? null
          : Border(bottom: BorderSide(color: context.appTheme.border)),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(11),
          height: context.wp(11),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hasDocument
                ? const Color(0xFFEAF6FF)
                : context.appTheme.border.withValues(alpha: 0.4),
          ),
          child: Icon(
            Icons.description_outlined,
            color: hasDocument
                ? context.appTheme.primary
                : context.appTheme.textSecondary,
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w600,
                  color: context.appTheme.textPrimary.withValues(alpha: 0.85),
                ),
              ),

              SizedBox(height: context.hp(0.5)),

              Text(
                hasDocument ? 'Document uploaded' : 'Document not uploaded',
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  color: hasDocument
                      ? context.appTheme.success
                      : context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: context.wp(2)),

        GestureDetector(
          onTap: hasDocument ? () => openDocument(context, document) : null,
          child: Container(
            width: context.wp(10),
            height: context.wp(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasDocument
                  ? context.appTheme.primary.withValues(alpha: 0.1)
                  : context.appTheme.border.withValues(alpha: 0.4),
            ),
            child: Icon(
              hasDocument ? Icons.visibility : Icons.visibility_off,
              size: context.sp(20),
              color: hasDocument
                  ? context.appTheme.primary
                  : context.appTheme.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
