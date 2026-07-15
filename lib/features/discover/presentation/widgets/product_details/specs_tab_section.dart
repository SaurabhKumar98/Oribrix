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
        final product = state.product!.product;

        final specs = <MapEntry<String, String>>[
          MapEntry('Brand', product.brand),
          MapEntry('Category', product.category),
          MapEntry('Sub Category', product.subCategory),
          ...product.attributes.map(
            (e) => MapEntry(e.name, e.value),
          ),
        ];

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
            children: List.generate(specs.length, (index) {
              final spec = specs[index];

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(4),
                      vertical: context.hp(2),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            spec.key,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: context.sp(14),
                            ),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            spec.value,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: context.sp(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (index != specs.length - 1)
                    Divider(
                      height: 1,
                      color: Colors.grey.shade200,
                    ),
                ],
              );
            }),
          ),
        );
      },
    );
  }
}