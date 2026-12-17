import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';

class RmcListingTile extends StatelessWidget {
  final RmcListing listing;

  const RmcListingTile({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final details = [
      listing.category,
      listing.location,
    ].where((item) => item.trim().isNotEmpty).join(' · ');

    return Material(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.radius(16)),
        onTap: () {
          if (listing.id.isEmpty) return;
          context.push(AppRoutes.rmcQuote, extra: listing.id);
        },
        child: Ink(
          padding: EdgeInsets.all(context.wp(3)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radius(16)),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            children: [
              _Logo(url: listing.logoUrl),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.name.isEmpty ? 'Ready-mix provider' : listing.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    if (details.isNotEmpty) ...[
                      SizedBox(height: context.hp(0.3)),
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w600,
                          color: theme.primary,
                        ),
                      ),
                    ],
                    if (listing.description.isNotEmpty) ...[
                      SizedBox(height: context.hp(0.3)),
                      Text(
                        listing.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          height: 1.3,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.textSecondary,
                size: context.sp(22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final String url;

  const _Logo({required this.url});

  @override
  Widget build(BuildContext context) {
    final size = context.wp(14);
    final radius = BorderRadius.circular(context.radius(12));
    if (url.isEmpty) return _fallback(context, size, radius);
    return AppCachedImage(
      imageUrl: url,
      width: size,
      height: size,
      borderRadius: radius,
      errorWidget: _fallback(context, size, radius),
    );
  }

  Widget _fallback(BuildContext context, double size, BorderRadius radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: 0.08),
        borderRadius: radius,
      ),
      child: Icon(
        Icons.foundation_outlined,
        color: context.appTheme.primary,
        size: context.sp(22),
      ),
    );
  }
}
