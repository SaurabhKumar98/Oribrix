import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductImageSection extends StatelessWidget {
  const ProductImageSection({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product!;
        return Container(
          padding: EdgeInsets.all(context.wp(4)),
          decoration: BoxDecoration(
            color: context.appTheme.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(context.radius(28)),
          ),
          child: Column(
            children: [
              Container(
                height: context.hp(32),
                decoration: BoxDecoration(
                  color: context.appTheme.white,
                  borderRadius: BorderRadius.circular(context.radius(24)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(context.radius(24)),
                  child: Image.asset(
                    product.gallery[state.selectedImage],
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(height: context.hp(2)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(product.gallery.length, (index) {
                  final selected = state.selectedImage == index;
                  return GestureDetector(
                    onTap: () {
                      context.read<ProductDetailsBloc>().add(
                        ProductImageChanged(index),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(right: context.wp(3)),
                      padding: EdgeInsets.all(context.wp(1)),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(context.radius(18)),
                        border: Border.all(
                          color: selected ? context.appTheme.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(context.radius(14)),
                        child: Image.asset(
                          product.gallery[index],
                          width: context.wp(18),
                          height: context.wp(18),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
