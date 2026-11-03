import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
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

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  late final ScrollController _scrollController;
  final ValueNotifier<bool> _isScrolled = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    _isScrolled.value = position.pixels > 10;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<OrdersBloc>();
      final state = bloc.state;

      if (!state.isLoading && !state.isPaginationLoading && state.hasMore) {
        bloc.add(const OrdersLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _isScrolled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: context.appTheme.background,
      body: SafeArea(
        child: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            return Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        context.wp(4),
                        context.hp(1),
                        context.wp(4),
                        0,
                      ),
                      child: ordersHeader(context),
                    ),
                    SizedBox(height: context.hp(2)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                      child: tabs(context, state),
                    ),
                    SizedBox(height: context.hp(2)),
                    Expanded(child: _buildContent(context, state)),
                  ],
                ),
              
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, OrdersState state) {
    if (state.isLoading) {
      return const _OrdersSkeleton();
    }

    if (state.orders.isEmpty) {
      return _EmptyOrders();
    }

    return RefreshIndicator(
      color: context.appTheme.primary,
      backgroundColor: context.appTheme.background,
      onRefresh: () async {
        final bloc = context.read<OrdersBloc>();
        bloc.add(const OrdersRefreshed());
        await bloc.stream.firstWhere((s) => !s.isLoading);
      },
      child: ListView.builder(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(0.5),
          context.wp(4),
          context.hp(12),
        ),
        itemCount: state.orders.length + (state.isPaginationLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.orders.length) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: context.hp(2)),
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

          return Padding(
            padding: EdgeInsets.only(bottom: context.hp(1.8)),
            child: orderCard(context, state.orders[index]),
          );
        },
      ),
    );
  }
}


class _EmptyOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.wp(10)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.wp(24),
              height: context.wp(24),
              decoration: BoxDecoration(
                color: theme.navy.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: context.sp(40),
                color: theme.navy,
              ),
            ),
            SizedBox(height: context.hp(2.5)),
            Text(
              'No orders found',
              style: TextStyle(
                fontSize: context.sp(17),
                fontWeight: FontWeight.w800,
                color: theme.textPrimary,
              ),
            ),
            SizedBox(height: context.hp(0.8)),
            Text(
              'Orders you place will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersSkeleton extends StatefulWidget {
  const _OrdersSkeleton();

  @override
  State<_OrdersSkeleton> createState() => _OrdersSkeletonState();
}

class _OrdersSkeletonState extends State<_OrdersSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity =
      Tween<double>(begin: 0.45, end: 1).animate(
    CurvedAnimation(parent: _c, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(BuildContext context, double w, double h, {double r = 8}) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: context.appTheme.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      margin: EdgeInsets.only(bottom: context.hp(1.8)),
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _bar(context, context.wp(11), context.wp(11), r: 14),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(context, context.wp(34), context.hp(1.6)),
                    SizedBox(height: context.hp(0.8)),
                    _bar(context, context.wp(18), context.hp(1.2)),
                  ],
                ),
              ),
              _bar(context, context.wp(18), context.hp(3), r: 20),
            ],
          ),
          SizedBox(height: context.hp(2)),
          Row(
            children: [
              _bar(context, context.wp(13), context.wp(13), r: 14),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(context, double.infinity, context.hp(1.5)),
                    SizedBox(height: context.hp(0.8)),
                    _bar(context, context.wp(14), context.hp(1.2)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(2)),
          Row(
            children: [
              Expanded(child: _bar(context, 0, context.hp(5.6), r: 30)),
              SizedBox(width: context.wp(3)),
              Expanded(child: _bar(context, 0, context.hp(5.6), r: 30)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(0.5),
        ),
        children: [_card(context), _card(context), _card(context)],
      ),
    );
  }
}