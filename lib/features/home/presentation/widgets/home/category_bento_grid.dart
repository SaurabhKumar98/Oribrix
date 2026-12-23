import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';

class CategoryBentoGrid extends StatelessWidget {
  final List<dynamic> categories;
  final ValueChanged<dynamic> onTap;

  const CategoryBentoGrid({
    super.key,
    required this.categories,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = context.wp(2.5);
        final half = (constraints.maxWidth - gap) / 2;
        final small = half * 0.6;
        final big = small * 2 + gap;
        final wide = half * 0.68;

        final featured = categories.take(5).toList();
        final rest = categories.skip(5).toList();

        Widget tile(int i, double w, double h) {
          if (i >= featured.length) return SizedBox(width: w, height: h);
          return SizedBox(
            width: w,
            height: h,
            child: RepaintBoundary(
              child: _FeaturedTile(
                rank: i + 1,
                category: featured[i],
                big: i == 0,
                onTap: () => onTap(featured[i]),
              ),
            ),
          );
        }

        Widget pairRow(int start, double h) {
          return Row(
            children: [
              tile(start, half, h),
              SizedBox(width: gap),
              tile(start + 1, half, h),
            ],
          );
        }

        final hasBento = featured.length >= 3;
        final smallWidth = (constraints.maxWidth - gap * 3) / 4;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasBento) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tile(0, half, big),
                  SizedBox(width: gap),
                  Column(
                    children: [
                      tile(1, half, small),
                      SizedBox(height: gap),
                      tile(2, half, small),
                    ],
                  ),
                ],
              ),
              if (featured.length > 3) ...[
                SizedBox(height: gap),
                pairRow(3, wide),
              ],
            ] else
              pairRow(0, wide),
            if (rest.isNotEmpty) ...[
              SizedBox(height: gap * 1.4),
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final c in rest)
                    SizedBox(
                      width: smallWidth,
                      child: RepaintBoundary(
                        child: _SmallTile(
                          category: c,
                          width: smallWidth,
                          onTap: () => onTap(c),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _FeaturedTile extends StatelessWidget {
  final int rank;
  final dynamic category;
  final bool big;
  final VoidCallback onTap;

  const _FeaturedTile({
    required this.rank,
    required this.category,
    required this.big,
    required this.onTap,
  });

  static const LinearGradient _overlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0x00000000), Color(0xB3000000)],
    stops: [0, 0.5, 1],
  );

  @override
  Widget build(BuildContext context) {
    final label = '${rank.toString().padLeft(2, '0')} / ${category.name}';
    final circle = context.wp(6.5);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.radius(18)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppCachedImage(
              imageUrl: category.image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            const DecoratedBox(decoration: BoxDecoration(gradient: _overlay)),
            Positioned(
              left: context.wp(2.5),
              right: circle + context.wp(3.5),
              bottom: context.wp(2.5),
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(big ? 12.5 : 11.5),
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              right: context.wp(2),
              bottom: context.wp(2),
              child: Container(
                width: circle,
                height: circle,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: context.sp(14),
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallTile extends StatelessWidget {
  final dynamic category;
  final double width;
  final VoidCallback onTap;

  const _SmallTile({
    required this.category,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(context.radius(14)),
            child: SizedBox(
              width: width,
              height: width * 0.78,
              child: AppCachedImage(
                imageUrl: category.image,
                width: width,
                height: width * 0.78,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: context.hp(0.8)),
          Text(
            category.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(10),
              height: 1.25,
              fontWeight: FontWeight.w500,
              color: context.appTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
