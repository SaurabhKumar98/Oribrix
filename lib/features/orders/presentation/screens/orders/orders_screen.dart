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

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    // Start pagination 300px before reaching bottom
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

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      body: SafeArea(
        child: BlocBuilder<OrdersBloc, OrdersState>(
          builder: (context, state) {
            return Column(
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

                SizedBox(height: context.hp(2.5)),

                Expanded(child: _buildOrdersContent(context, state)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrdersContent(BuildContext context, OrdersState state) {
    // Initial loading / tab loading
    if (state.isLoading) {
      return Center(
        child: SizedBox(
          height: context.wp(8),
          width: context.wp(8),
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: context.appTheme.primary,
          ),
        ),
      );
    }

    if (state.orders.isEmpty) {
      return Center(
        child: Text(
          'No Orders Found',
          style: TextStyle(
            fontSize: context.sp(16),
            fontWeight: FontWeight.w600,
            color: context.appTheme.textSecondary,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(0.5),
      ),
      itemCount: state.orders.length + (state.isPaginationLoading ? 1 : 0),
      itemBuilder: (context, index) {
        // Bottom pagination loader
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

        final order = state.orders[index];

        return Padding(
          padding: EdgeInsets.only(bottom: context.hp(1.8)),
          child: orderCard(context, order),
        );
      },
    );
  }
}
