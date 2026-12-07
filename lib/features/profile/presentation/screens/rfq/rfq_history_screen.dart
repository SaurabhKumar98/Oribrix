import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/open_rfq_banner.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_empty.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_error.dart';

class RfqHistoryScreen extends StatelessWidget {
  const RfqHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<RfqBloc>()
        ..add(const LoadRfqHistory())
        ..add(const CheckOpenRfq()),
      child: const _RfqHistoryView(),
    );
  }
}

class _RfqHistoryView extends StatelessWidget {
  const _RfqHistoryView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,

      appBar: AppAppBar(title: "RFQ History"),

      body: const RfqHistoryBody(),
    );
  }
}

class RfqHistoryBody extends StatefulWidget {
  const RfqHistoryBody({super.key});

  @override
  State<RfqHistoryBody> createState() => _RfqHistoryBodyState();
}

class _RfqHistoryBodyState extends State<RfqHistoryBody> {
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
      final bloc = context.read<RfqBloc>();
      final state = bloc.state;

      if (!state.rfqHistoryLoading &&
          !state.isPaginationLoading &&
          state.hasMore) {
        bloc.add(const RfqHistoryLoadMore());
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
    return BlocConsumer<RfqBloc, RfqState>(
      listenWhen: (previous, current) =>
          previous.isPlaceOrderSuccess != current.isPlaceOrderSuccess ||
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage,
      listener: (context, state) {
        if (state.isPlaceOrderSuccess) {
          context.go(AppRoutes.orderPlaced);
          return;
        }

        if (state.errorMessage.isNotEmpty) {
          AppToast.error(context, state.errorMessage);
        }

        if (state.successMessage.isNotEmpty) {
          AppToast.success(context, state.successMessage);
        }
      },
      builder: (context, state) {
        if (state.rfqHistoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.rfqHistoryError.isNotEmpty && state.rfqHistory.isEmpty) {
          return RfqHistoryError(
            message: state.rfqHistoryError,
            onRetry: () {
              context.read<RfqBloc>().add(const LoadRfqHistory());
            },
          );
        }

        if (state.rfqHistory.isEmpty) {
          return const RfqHistoryEmpty();
        }

        final showOpenBanner =
            state.hasOpenQuotation ||
            state.rfqHistory.any((rfq) => rfq.blocksNewRequest);

        return ListView.separated(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            context.wp(5),
            context.hp(1.5),
            context.wp(5),
            context.hp(4),
          ),
          itemCount:
              state.rfqHistory.length +
              (showOpenBanner ? 1 : 0) +
              (state.isPaginationLoading ? 1 : 0),
          separatorBuilder: (_, __) {
            return SizedBox(height: context.hp(1.5));
          },
          itemBuilder: (context, index) {
            if (showOpenBanner && index == 0) {
              return const OpenRfqBanner();
            }

            final itemIndex = showOpenBanner ? index - 1 : index;
            if (itemIndex == state.rfqHistory.length) {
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
            final rfq = state.rfqHistory[itemIndex];

            return RfqHistoryCard(rfq: rfq, state: state);
          },
        );
      },
    );
  }
}
