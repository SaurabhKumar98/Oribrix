import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductInfoSection extends StatelessWidget {
  final String productId;
  const ProductInfoSection({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final details = state.product;

        if (details == null) {
          return const SizedBox.shrink();
        }

        final product = details.product;
        final double rating =
            double.tryParse(details.rating?.toString() ?? '') ?? 0;
        final bool isBestSeller = details.bestSeller == true;
        final bool isExpress = details.expressDelivery == true;
        final theme = context.appTheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: _BrandRow(brand: product.brand)),
                if (rating > 0) ...[
                  SizedBox(width: context.wp(3)),
                  _RatingChip(rating: rating),
                ],
              ],
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              product.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(17.5),
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
            if (isBestSeller || isExpress) ...[
              SizedBox(height: context.hp(1)),
              Wrap(
                spacing: context.wp(2),
                runSpacing: context.hp(0.6),
                children: [
                  if (isBestSeller)
                    _Badge(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Best seller',
                      color: theme.warning,
                    ),
                  if (isExpress)
                    _Badge(
                      icon: Icons.bolt_rounded,
                      label: 'Express delivery',
                      color: theme.primary,
                    ),
                ],
              ),
            ],
            if (product.description.trim().isNotEmpty) ...[
              SizedBox(height: context.hp(1.2)),
              Divider(
                height: 1,
                thickness: 0.8,
                color: theme.border.withValues(alpha: 0.8),
              ),
              SizedBox(height: context.hp(1.2)),
              Text(
                'About this product',
                style: TextStyle(
                  fontSize: context.sp(13.5),
                  fontWeight: FontWeight.w700,
                  color: theme.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(0.5)),
              _ExpandableText(text: product.description.trim()),
            ],
          ],
        );
      },
    );
  }
}

class _BrandRow extends StatelessWidget {
  final String brand;
  const _BrandRow({required this.brand});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.verified_rounded, size: context.sp(15), color: theme.primary),
        SizedBox(width: context.wp(1.4)),
        Flexible(
          child: Text(
            brand,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w700,
              color: theme.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _RatingChip extends StatelessWidget {
  final double rating;
  const _RatingChip({required this.rating});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.2),
        vertical: context.hp(0.4),
      ),
      decoration: BoxDecoration(
        color: theme.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: context.sp(15), color: theme.warning),
          SizedBox(width: context.wp(0.8)),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Badge({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.4),
        vertical: context.hp(0.5),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radius(8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: context.sp(14), color: color),
          SizedBox(width: context.wp(1)),
          Text(
            label,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isLong = widget.text.length > 150;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            maxLines: _expanded || !isLong ? null : 3,
            overflow: TextOverflow.fade,
            style: TextStyle(
              fontSize: context.sp(12.5),
              height: 1.5,
              fontWeight: FontWeight.w500,
              color: context.appTheme.textSecondary,
            ),
          ),
        ),
        if (isLong)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.only(top: context.hp(0.5)),
              child: Text(
                _expanded ? 'Show less' : 'Read more',
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}