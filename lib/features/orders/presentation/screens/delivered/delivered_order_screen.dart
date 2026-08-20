import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/delivered_order_item_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/delivered_status_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/invoice_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/rating_submit_button.dart';

class DeliveredOrderScreen extends StatefulWidget {
  final String orderId;

  const DeliveredOrderScreen({super.key, required this.orderId});

  @override
  State<DeliveredOrderScreen> createState() => _DeliveredOrderScreenState();
}

class _DeliveredOrderScreenState extends State<DeliveredOrderScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DeliveredOrderBloc(sl<DeliveredOrderRepository>())
            ..add(DeliveredOrderLoaded(widget.orderId)),
      child: const _DeliveredOrderView(),
    );
  }
}

class _DeliveredOrderView extends StatelessWidget {
  const _DeliveredOrderView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeliveredOrderBloc, DeliveredOrderState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.isSubmitSuccess != current.isSubmitSuccess,
      listener: (context, state) {
        if (state.errorMessage.isNotEmpty) {
          AppToast.error(context, state.errorMessage);
        }

        if (state.isSubmitSuccess) {
          AppToast.success(context, 'Ratings submitted successfully');
          context.pop();
        }
      },
      child: BlocBuilder<DeliveredOrderBloc, DeliveredOrderState>(
        builder: (context, state) {
          final order = state.order;

          final hasAlreadyRated =
              order?.items.any((item) => item.rating > 0) ?? false;

          if (state.loading) {
            return const Scaffold(
              appBar: AppAppBar(title: ''),
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (order == null) {
            return const Scaffold(
              appBar: AppAppBar(title: 'Delivered Order'),
              body: Center(child: Text('Unable to load order details')),
            );
          }

          return Scaffold(
            backgroundColor: context.appTheme.background,

            appBar: AppAppBar(title: order.orderDisplayId),

            bottomNavigationBar: hasAlreadyRated
                ? null
                : ratingSubmitButton(context, state),

            body: SafeArea(
              top: false,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(2),
                  context.wp(4),
                  context.hp(3),
                ),
                children: [
                  deliveredStatusCard(
                    context,
                    title: 'Delivered on',
                    subtitle:
                        "${DateFormatter.formatDate(order.deliveredDate)} • ${order.deliveredTime}",
                  ),

                  SizedBox(height: context.hp(2)),

                  invoiceCard(
                    context,
                    title: 'Invoice',
                    subtitle: order.orderDisplayId,
                    link: order.invoiceLink,
                  ),

                  SizedBox(height: context.hp(2.5)),

                  Text(
                    hasAlreadyRated
                        ? "Thank you for your feedback!"
                        : 'How was your order?',
                    style: TextStyle(
                      fontSize: context.sp(20),
                      fontWeight: FontWeight.bold,
                      color: context.appTheme.textPrimary,
                    ),
                  ),

                  SizedBox(height: context.hp(0.6)),

                  Text(
                    hasAlreadyRated
                        ? 'Your ratings and experience help us serve you better.'
                        : 'Rate each product and share your experience with us.',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(2)),

                  ...order.items.map(
                    (item) => Padding(
                      padding: EdgeInsets.only(bottom: context.hp(1.5)),
                      child: DeliveredOrderItemCard(item: item),
                    ),
                  ),
                  SizedBox(height: context.hp(2)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
