import 'package:flutter/foundation.dart';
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
    _scrollController.addListener(_maybeLoadMore);
  }

  void _maybeLoadMore() {
    if (!mounted || !_scrollController.hasClients) return;

    final position = _scrollController.position;
    final nearEnd =
        position.maxScrollExtent <= 0 ||
        position.pixels >= position.maxScrollExtent - 300;

    if (!nearEnd) return;

    final bloc = context.read<ReorderHistoryBloc>();
    final state = bloc.state;

    if (kDebugMode) {
      debugPrint(
        'PAGINATION nearEnd loading=${state.isLoading} '
        'pagLoading=${state.isPaginationLoading} '
        'hasMore=${state.hasMore} count=${state.orders.length}',
      );
    }

    if (!state.isLoading &&
        !state.isPaginationLoading &&
        state.hasMore &&
        state.orders.isNotEmpty) {
      bloc.add(const ReOrdersLoadMore());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_maybeLoadMore)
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
      child: BlocListener<ReorderHistoryBloc, ReorderHistoryState>(
        listenWhen: (previous, current) =>
            previous.orders.length != current.orders.length,
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMore());
        },
        child: BlocBuilder<ReorderHistoryBloc, ReorderHistoryState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: context.appTheme.background,
              appBar: AppAppBar(title: 'Order Again',showBackButton: false),
              body: _buildBody(context, state),
            );
          },
        ),
      ),
    );
  }

  Future<void> _onRefresh(BuildContext context) async {
    final bloc = context.read<ReorderHistoryBloc>();
    bloc.add(const LoadReorderHistory(isRefresh: true));
    await bloc.stream.firstWhere((s) => !s.isLoading && !s.isPaginationLoading);
  }

  Widget _buildBody(BuildContext context, ReorderHistoryState state) {
    if (state.isLoading && state.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.orders.isEmpty) {
      return RefreshIndicator(
        color: context.appTheme.primary,
        backgroundColor: context.appTheme.background,
        onRefresh: () => _onRefresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          children: [
            SizedBox(height: context.hp(18)),
            _buildEmpty(context),
          ],
        ),
      );
    }

    final bottomInset = MediaQuery.of(context).padding.bottom;

    return RefreshIndicator(
      color: context.appTheme.primary,
      backgroundColor: context.appTheme.background,
      onRefresh: () => _onRefresh(context),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(1.6),
          context.wp(4),
          context.hp(12) + bottomInset,
        ),
        itemCount: state.orders.length + (state.isPaginationLoading ? 1 : 0),
        separatorBuilder: (_, __) => SizedBox(height: context.hp(1.6)),
        itemBuilder: (context, index) {
          if (index == state.orders.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(1.5)),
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
            state.isReordering && state.reorderingOrderId == order.id,
          );
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: context.wp(22),
            height: context.wp(22),
            decoration: BoxDecoration(
              color: theme.navy.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: context.sp(34),
              color: theme.navy,
            ),
          ),
          SizedBox(height: context.hp(2)),
          Text(
            'No orders yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textPrimary,
              fontSize: context.sp(17),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: context.hp(0.7)),
          Text(
            'Your delivered orders will appear here so you can reorder in one tap.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.textSecondary,
              fontSize: context.sp(12.5),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}