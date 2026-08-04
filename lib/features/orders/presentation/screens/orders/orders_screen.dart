import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/order_card.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/orders_header.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/tabs.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrdersBloc(sl<OrdersRepository>())..add(const OrdersInitialLoaded()),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,

      body: SafeArea(
        child: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            final filteredOrders = _filteredOrders(state);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1.5),
                  ),

                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        ordersHeader(context),

                        SizedBox(height: context.hp(2)),

                        tabs(context, state),

                        SizedBox(height: context.hp(2.5)),
                      ],
                    ),
                  ),
                ),

                if (filteredOrders.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'No Orders Found',
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF7B7B7B),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: context.wp(4)),

                    sliver: SliverList.builder(
                      itemCount: filteredOrders.length,

                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];

                        return Padding(
                          padding: EdgeInsets.only(bottom: context.hp(1.8)),
                          child: orderCard(context, order),
                        );
                      },
                    ),
                  ),

                // SliverPadding(
                //   padding: EdgeInsets.symmetric(
                //     horizontal: context.wp(4),
                //     vertical: context.hp(1),
                //   ),

                //   sliver: SliverToBoxAdapter(
                //     child: Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         Text(
                //           'One-Tap Orders',
                //           style: TextStyle(
                //             fontSize: context.sp(24),
                //             fontWeight: FontWeight.w700,
                //           ),
                //         ),

                //         SizedBox(height: context.hp(2)),

                //         ...state.oneTapOrders.map(
                //           (item) => Padding(
                //             padding: EdgeInsets.only(bottom: context.hp(1.5)),
                //             child: oneTapCard(context, item),
                //           ),
                //         ),

                //         SizedBox(height: context.hp(10)),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<OrderModel> _filteredOrders(OrdersState state) {
    switch (state.selectedTab) {
      case 1:
        return state.orders
            .where((e) => e.displayStatus.toUpperCase() == "ACTIVE")
            .toList();

      case 2:
        return state.orders
            .where((e) => e.displayStatus.toUpperCase() == "DELIVERED")
            .toList();

      case 3:
        return state.orders
            .where((e) => e.displayStatus.toUpperCase() == "CANCELLED")
            .toList();

      default:
        return state.orders;
    }
  }
}
