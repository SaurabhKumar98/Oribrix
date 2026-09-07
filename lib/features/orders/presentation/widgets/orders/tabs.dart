import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

Widget tabs(BuildContext context, OrdersState state) {
  final tabNames = ['All', 'Active', 'Delivered', 'Cancelled'];

  return Row(
    children: List.generate(tabNames.length, (index) {
      final isSelected = state.selectedTab == index;

      return Expanded(
        child: GestureDetector(
          onTap: () {
            if (state.selectedTab == index) return;

            context.read<OrdersBloc>().add(OrdersTabChanged(index));
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: context.hp(4),
            margin: EdgeInsets.only(
              right: index != tabNames.length - 1 ? context.wp(1) : 0,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? context.appTheme.primary
                  : context.appTheme.border,
              borderRadius: BorderRadius.circular(context.radius(10)),
            ),
            child: Center(
              child: Text(
                tabNames[index],
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? context.appTheme.white
                      : context.appTheme.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }),
  );
}
