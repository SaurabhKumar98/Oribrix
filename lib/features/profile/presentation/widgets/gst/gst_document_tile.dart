import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_document_model.dart';

Widget gstDocumentTile(BuildContext context, GstDocumentModel document) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(5),
      vertical: context.hp(2),
    ),

    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.appTheme.border)),
    ),

    child: Row(
      children: [
        Container(
          width: context.wp(12),
          height: context.wp(12),

          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFEAF6FF),
          ),

          child: Icon(
            Icons.description_outlined,
            color: context.appTheme.primary,
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                document.title,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: context.hp(0.4)),

              Text(
                document.subtitle,
                style: TextStyle(fontSize: context.sp(13), color: Colors.grey),
              ),
            ],
          ),
        ),

        Container(
          width: context.wp(10),
          height: context.wp(10),

          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFF6F6F6),
          ),

          child: const Icon(Icons.download_rounded, size: 20),
        ),
      ],
    ),
  );
}
