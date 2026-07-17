import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/delivered_status_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/invoice_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/rating_card.dart';
import 'package:housizy/features/orders/presentation/widgets/delivered/refer_earn_card.dart';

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
            ..add(const DeliveredOrderLoaded()),

      child: _DeliveredOrderView(orderId: widget.orderId),
    );
  }
}

class _DeliveredOrderView extends StatelessWidget {
  final String orderId;
  const _DeliveredOrderView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveredOrderBloc, DeliveredOrderState>(
      builder: (context, state) {
        final order = state.order;

        if (state.loading || order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(title: 'Delivered $orderId'),

          body: SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsets.all(context.wp(4)),
              children: [
                deliveredStatusCard(
                  context,
                  title: order.deliveredTime,
                  subtitle: order.deliveredDate,
                ),

                SizedBox(height: context.hp(2)),

                invoiceCard(
                  context,
                  title: order.invoiceTitle,
                  subtitle: order.invoiceSubtitle,
                ),

                SizedBox(height: context.hp(2)),

                referEarnCard(context, code: order.referralCode),

                SizedBox(height: context.hp(2)),

                ratingCard(
                  context,
                  rating: state.rating,
                  onRatingChanged: (value) {
                    context.read<DeliveredOrderBloc>().add(
                      RatingChanged(value),
                    );
                  },
                ),

                SizedBox(height: context.hp(3)),
              ],
            ),
          ),
        );
      },
    );
  }
}
