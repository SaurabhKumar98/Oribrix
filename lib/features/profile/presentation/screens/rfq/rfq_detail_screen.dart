import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_card.dart';

class RfqDetailScreen extends StatelessWidget {
  final String rfqId;

  const RfqDetailScreen({super.key, required this.rfqId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RfqBloc>()..add(LoadRfqDetail(rfqId)),
      child: _RfqDetailView(rfqId: rfqId),
    );
  }
}

class _RfqDetailView extends StatelessWidget {
  final String rfqId;

  const _RfqDetailView({required this.rfqId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      appBar: const AppAppBar(title: 'RFQ Details'),
      body: BlocConsumer<RfqBloc, RfqState>(
        listenWhen: (previous, current) =>
            previous.isPlaceOrderSuccess != current.isPlaceOrderSuccess ||
            previous.rfqDeleted != current.rfqDeleted ||
            (previous.errorMessage != current.errorMessage &&
                current.errorMessage.isNotEmpty),
        listener: (context, state) {
          if (state.rfqDeleted) {
            context.pop();
            return;
          }
          if (state.isPlaceOrderSuccess) {
            context.go(AppRoutes.orderPlaced);
            return;
          }
          if (state.errorMessage.isNotEmpty) {
            AppToast.error(context, state.errorMessage);
          }
        },
        builder: (context, state) {
          if (state.rfqDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final rfq = state.rfqDetail;
          if (rfq == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(context.wp(6)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.rfqDetailError.isEmpty
                          ? 'Unable to load this RFQ'
                          : state.rfqDetailError,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(13),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                    SizedBox(height: context.hp(1.6)),
                    ElevatedButton(
                      onPressed: () {
                        context.read<RfqBloc>().add(LoadRfqDetail(rfqId));
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(
              context.wp(4),
              context.hp(2),
              context.wp(4),
              context.hp(3),
            ),
            children: [
              RfqHistoryCard(rfq: rfq, state: state),
            ],
          );
        },
      ),
    );
  }
}
