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

class _ReorderHistoryView extends StatefulWidget {
  const _ReorderHistoryView();

  @override
  State<_ReorderHistoryView> createState() => _ReorderHistoryViewState();
}

class _ReorderHistoryViewState extends State<_ReorderHistoryView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<ReorderHistoryBloc>();
      final state = bloc.state;

      if (!state.isLoading &&
          !state.isPaginationLoading &&
          state.hasMore &&
          state.orders.isNotEmpty) {
        bloc.add(const ReOrdersLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReorderHistoryBloc, ReorderHistoryState>(
      listenWhen: (previous, current) =>
          previous.isReorderSuccess != current.isReorderSuccess ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.isReorderSuccess) {
          context.push(AppRoutes.cart, extra: true);
          return;
        }

        if (state.errorMessage.isNotEmpty) {
          AppToast.error(context, state.errorMessage);
        }
      },
      child: BlocBuilder<ReorderHistoryBloc, ReorderHistoryState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: AppAppBar(title: ''),
            body: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1),
              ),
              child: Column(
                children: [
                  if (state.orders.isNotEmpty) ...[
                    reorderBanner(context),
                    SizedBox(height: context.hp(2.2)),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          state.orders.length +
                          (state.isPaginationLoading ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          SizedBox(height: context.hp(2)),
                      itemBuilder: (context, index) {
                        if (index == state.orders.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: context.hp(2),
                            ),
                            child: Center(
                              child: SizedBox(
                                height: context.wp(6),
                                width: context.wp(6),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: context.appTheme.primary,
                                ),
                              ),
                            ),
                          );
                        }

                        final order = state.orders[index];

                        return reorderOrderCard(
                          context,
                          order,
                          state.isReordering,
                        );
                      },
                    ),
                  ] else
                    _buildEmptyHistoryCard(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyHistoryCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(5),
        vertical: context.hp(5),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(
          color: context.appTheme.primary.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.05),
            blurRadius: context.radius(10),
            offset: Offset(0, context.hp(0.5)),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: context.wp(16),
            height: context.wp(16),
            decoration: BoxDecoration(
              color: context.appTheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: context.sp(28),
              color: context.appTheme.primary,
            ),
          ),
          SizedBox(height: context.hp(1.8)),
          Text(
            'No History Found',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appTheme.black,
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.hp(0.7)),
          Text(
            'Your delivered orders will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.appTheme.black.withValues(alpha: 0.55),
              fontSize: context.sp(11.5),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
