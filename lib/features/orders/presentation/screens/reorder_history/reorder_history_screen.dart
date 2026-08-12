import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_event.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_state.dart';
import 'package:housizy/features/orders/presentation/widgets/reorder_history/reorder_banner.dart';
import 'package:housizy/features/orders/presentation/widgets/reorder_history/reorder_order_card.dart';

class ReorderHistoryScreen extends StatelessWidget {
  const ReorderHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReorderHistoryBloc(sl<ReorderHistoryRepository>())
            ..add(const LoadReorderHistory()),
      child: const _ReorderHistoryView(),
    );
  }
}

class _ReorderHistoryView extends StatelessWidget {
  const _ReorderHistoryView();
  @override
  Widget build(BuildContext context) {
    return BlocListener<ReorderHistoryBloc, ReorderHistoryState>(
      listenWhen: (previous, current) =>
          previous.isReorderSuccess != current.isReorderSuccess ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.isReorderSuccess) {
          context.push(AppRoutes.dashboard, extra: 2);
          return;
        }

        if (state.errorMessage.isNotEmpty) {
          AppToast.error(context, state.errorMessage);
        }
      },
      child: BlocBuilder<ReorderHistoryBloc, ReorderHistoryState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(child: CircularProgressIndicator());
          }
          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: AppAppBar(title: "Order History"),
            body: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(4),
                  vertical: context.hp(1),
                ),
                child: Column(
                  children: [
                    reorderBanner(context),
                    SizedBox(height: context.hp(2.2)),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.orders.length,
                      separatorBuilder: (_, _) =>
                          SizedBox(height: context.hp(2)),
                      itemBuilder: (context, index) {
                        return reorderOrderCard(
                          context,
                          state.orders[index],
                          state.isReordering,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
