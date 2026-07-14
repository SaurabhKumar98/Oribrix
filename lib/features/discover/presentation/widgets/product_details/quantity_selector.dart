import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(2),
            vertical: context.hp(0.8),
          ),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(30)),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (state.quantity > 1) {
                    context.read<ProductDetailsBloc>().add(
                      ProductQuantityChanged(state.quantity - 1),
                    );
                  }
                },
                child: Icon(Icons.remove, size: context.sp(20)),
              ),
              SizedBox(width: context.wp(5)),
              Text(
                '${state.quantity}',
                style: TextStyle(
                  fontSize: context.sp(17),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: context.wp(5)),
              GestureDetector(
                onTap: () {
                  context.read<ProductDetailsBloc>().add(
                    ProductQuantityChanged(state.quantity + 1),
                  );
                },
                child: Icon(Icons.add, size: context.sp(20)),
              ),
            ],
          ),
        );
      },
    );
  }
}
