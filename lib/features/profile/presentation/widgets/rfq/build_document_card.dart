import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';

Widget buildDocumentCard(BuildContext context) {
  return buildSectionCard(
    context,

    icon: Icons.description_outlined,

    title: 'Document',

    child: InkWell(
      onTap: () {},

      borderRadius: BorderRadius.circular(context.radius(16)),

      child: Container(
        width: double.infinity,

        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.8),
        ),

        decoration: BoxDecoration(
          color: context.appTheme.background,

          borderRadius: BorderRadius.circular(context.radius(16)),

          border: Border.all(color: context.appTheme.border),
        ),

        child: Row(
          children: [
            Container(
              height: context.wp(11),
              width: context.wp(11),

              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: 0.08),

                borderRadius: BorderRadius.circular(context.radius(10)),
              ),

              child: Icon(
                Icons.upload_file_outlined,
                color: context.appTheme.primary,
              ),
            ),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Attach Document',

                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: context.hp(0.4)),

                  Text(
                    'Optional • PDF, JPG or PNG',

                    style: TextStyle(
                      fontSize: context.sp(11),
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: context.sp(15),
              color: context.appTheme.textSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}
