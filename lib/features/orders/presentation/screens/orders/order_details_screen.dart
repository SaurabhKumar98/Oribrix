import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_event.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_state.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/delivery_address_card.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/delivery_breakdown_card.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/order_info_card.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/pricing_summary_card.dart';
import 'package:housizy/features/orders/presentation/widgets/orders/products_section.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OrdersBloc(sl<OrdersRepository>())..add(OrderDetailsLoaded(orderId)),
      child: const _OrderDetailsView(),
    );
  }
}

class _OrderDetailsView extends StatelessWidget {
  const _OrderDetailsView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: context.appTheme.background,
        appBar: AppBar(
          leading: Padding(
            padding: EdgeInsets.all(context.radius(10)),
            child: const AppBackButton(),
          ),
          title: Text(
            "Order Details",
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.w600,
              color: context.appTheme.black,
            ),
          ),
          centerTitle: true,
          surfaceTintColor: context.appTheme.white,
        ),
        body: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.errorMessage != null) {
              return Center(child: Text(state.errorMessage!));
            }

            final order = state.orderDetails?.data;

            if (order == null) {
              return const Center(child: Text("No Order Found"));
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(context.wp(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderInfoCard(order: order),

                  SizedBox(height: context.hp(2)),

                  if (order.deliveryAddress != null)
                    DeliveryAddressCard(address: order.deliveryAddress!),
                  SizedBox(height: context.hp(2)),

                  ProductsSection(items: order.items),

                  SizedBox(height: context.hp(2)),

                  // if (order.deliveryBreakdown.isNotEmpty)
                  //   DeliveryBreakdownCard(deliveries: order.deliveryBreakdown),

                  // SizedBox(height: context.hp(2)),

                  PricingSummaryCard(pricing: order),

                  // SizedBox(height: context.hp(2)),

                  // NotesCard(notes: order.notes),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
