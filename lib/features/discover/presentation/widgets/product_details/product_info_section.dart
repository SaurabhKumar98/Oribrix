import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(context.wp(2)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: context.appTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: context.appTheme.primary.withValues(alpha: 0.3),
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.brand.toUpperCase(),
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.textPrimary,
                    ),
                  ),
                  SizedBox(width: context.wp(2)),
                  Icon(
                    Icons.verified,
                    color: context.appTheme.primary,
                    size: context.sp(18),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.hp(1)),
            Text(
              product.name,
              style: TextStyle(
                fontSize: context.sp(25),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: context.hp(1)),
            Wrap(
              spacing: context.wp(3),
              runSpacing: context.hp(1),
              children: [
                _chip(context, product.subtitle),
                _chip(context, '# HSN —'),
                _chip(context, 'Carton'),
              ],
            ),
            SizedBox(height: context.hp(2)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.white,
                borderRadius: BorderRadius.circular(context.radius(30)),
                boxShadow: [
                  BoxShadow(
                    color: context.appTheme.primary.withValues(alpha: 0.3),
                    offset: Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.orange, size: 18),
                  SizedBox(width: context.wp(1)),
                  Text(
                    '${product.rating}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(15),
                    ),
                  ),
                  Text(
                    ' (${product.reviews})',
                    style: TextStyle(color: context.appTheme.textSecondary),
                  ),
                  SizedBox(width: context.wp(3)),
                  Container(
                    width: 1,
                    height: context.hp(2),
                    color: context.appTheme.border,
                  ),
                  SizedBox(width: context.wp(3)),
                  Text(
                    '${product.soldCount} sold this week',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(BuildContext context, String text) {
    return Container(
      padding: EdgeInsets.all(context.wp(2)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(30)),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.3),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: context.sp(12),
          fontWeight: FontWeight.w600,
          color: context.appTheme.textSecondary,
        ),
      ),
    );
  }
}
