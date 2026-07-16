import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:housizy/features/cart/presentation/widgets/checkout_button.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_slot.dart';
import 'package:housizy/features/cart/presentation/widgets/header.dart';
import 'package:housizy/features/cart/presentation/widgets/summary_card.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CartBloc>()..add(const CartInitialLoaded()),
      child: const _CartView(),
    );
  }
}

class _CartView extends StatelessWidget {
  const _CartView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final items = state.cart?.items ?? [];
        return Scaffold(
          backgroundColor: context.appTheme.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header(context),
                  SizedBox(height: context.hp(2.2)),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: context.hp(1.5)),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return cartItemCard(
                        context,
                        item: item ,
                        bloc: context.read<CartBloc>(),
                      );
                    },
                  ),
                  SizedBox(height: context.hp(2.2)),
                  deliverySlot(context),
                  SizedBox(height: context.hp(2.2)),
                  summaryCard(context, state),
                  SizedBox(height: context.hp(3)),
                  checkoutButton(context, state),
                  SizedBox(height: context.hp(12)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
