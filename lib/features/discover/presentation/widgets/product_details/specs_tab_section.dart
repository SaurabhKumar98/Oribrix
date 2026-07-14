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
        final product = state.product!;
        return Container(
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(24)),
            boxShadow: [
              BoxShadow(
                color: context.appTheme.primary.withValues(alpha: 0.25),
                offset: Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: product.specs.map((spec) {
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(4),
                  vertical: context.hp(2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        spec.title,
                        style: TextStyle(
                          color: context.appTheme.textSecondary,
                          fontSize: context.sp(14),
                        ),
                      ),
                    ),
                    Text(
                      spec.value,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: context.sp(14),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
