import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

class ReviewCard extends StatelessWidget {
  final String name;
  final String rating;
  final String comment;
  final String profileImg;

  const ReviewCard({
    super.key,
    required this.name,
    required this.rating,
    required this.comment,
    required this.profileImg,
  });

  @override
  Widget build(BuildContext context) {
    final double ratingValue = double.tryParse(rating) ?? 0;

    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 4),
            color: context.appTheme.shadow,
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileImage(context),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.bold,
                        color: context.appTheme.textPrimary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.6)),

                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          index < ratingValue.floor()
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: context.sp(20),
                          color: context.appTheme.warning,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: context.hp(1)),

          Text(
            'Review',
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.bold,
              color: context.appTheme.textSecondary,
            ),
          ),

          SizedBox(height: context.hp(0.5)),
          if (comment.trim().isNotEmpty)
            Text(
              comment,
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textPrimary,
              ),
            )
          else
            Text(
              'No comment provided.',
              style: TextStyle(
                fontSize: context.sp(15),
                height: 1.5,
                color: context.appTheme.textSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    return Container(
      width: context.wp(12),
      height: context.wp(12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: context.appTheme.border, width: 0.5),
      ),
      child: ClipOval(
        child: profileImg.isNotEmpty
            ? AppCachedImage(imageUrl: profileImg)
            : _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: context.appTheme.background,
      child: Icon(
        Icons.person_outline_rounded,
        size: context.sp(22),
        color: context.appTheme.textSecondary,
      ),
    );
  }
}
