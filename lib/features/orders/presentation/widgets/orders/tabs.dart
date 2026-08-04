import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';

Widget tabs(BuildContext context, OrdersState state) {
  final tabs = ['All', 'Active', 'Delivered','Cancelled'];

  return Row(
    children: List.generate(tabs.length, (index) {
      final isSelected = state.selectedTab == index;

      return Expanded(
        child: GestureDetector(
          onTap: () {
            context.read<OrdersBloc>().add(OrdersTabChanged(index));
          },

          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),

            height: context.hp(5),

            margin: EdgeInsets.only(
              right: index != tabs.length - 1 ? context.wp(1) : 0,
            ),

            decoration: BoxDecoration(
              color: isSelected
                  ? context.appTheme.primary
                  : context.appTheme.border,

              borderRadius: BorderRadius.circular(context.radius(10)),
            ),

            child: Center(
              child: Text(
                tabs[index],

                style: TextStyle(
                  fontSize: context.sp(14),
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
