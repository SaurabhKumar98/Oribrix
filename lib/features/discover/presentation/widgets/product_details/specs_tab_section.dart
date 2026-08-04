import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class SpecsTabSection extends StatelessWidget {
  const SpecsTabSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product?.product;

        if (product == null) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Product Details",
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: context.hp(1)),

            Container(
              decoration: BoxDecoration(
                color: context.appTheme.white,
                borderRadius: BorderRadius.circular(context.radius(24)),
                boxShadow: [
                  BoxShadow(
                    color: context.appTheme.primary.withValues(alpha: .15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRow(context, "Brand", product.brand),
                  _divider(),
                  _buildRow(context, "Category", product.category),
                  _divider(),
                  _buildRow(context, "Sub Category", product.subCategory),

                  if (product.attributes.isNotEmpty) ...[
                    _divider(),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(4),
                        vertical: context.hp(1.5),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Attributes",
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.bold,
                            color: context.appTheme.primary,
                          ),
                        ),
                      ),
                    ),

                    ...List.generate(product.attributes.length, (index) {
                      final attribute = product.attributes[index];

                      return Column(
                        children: [
                          _buildRow(context, attribute.name, attribute.value),
                          if (index != product.attributes.length - 1)
                            _divider(),
                        ],
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: TextStyle(
                fontSize: context.sp(14),
                color: Colors.grey.shade700,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, thickness: .8, color: Colors.grey.shade200);
  }
}
