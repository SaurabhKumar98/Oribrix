import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductTabBar extends StatelessWidget {
  const ProductTabBar({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final tabs = ['Specs', 'Delivery', 'Reviews'];
        return Container(
          padding: EdgeInsets.all(context.wp(1)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(30)),
            boxShadow: [
              BoxShadow(
                color: context.appTheme.primary.withValues(alpha: 0.2),
                offset: Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: List.generate(tabs.length, (index) {
              final selected = state.selectedTab == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    context.read<ProductDetailsBloc>().add(
                      ProductTabChanged(index),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
                    decoration: BoxDecoration(
                      color: selected
                          ? context.appTheme.primary.withValues(alpha: 0.6)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(context.radius(24)),
                    ),
                    child: Center(
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: selected ? context.appTheme.white : context.appTheme.black,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
