import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_empty.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_error.dart';

class RfqHistoryScreen extends StatelessWidget {
  const RfqHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: sl<RfqBloc>()..add(const LoadRfqHistory()),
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

      appBar: AppBar(
        backgroundColor: context.appTheme.white,
        surfaceTintColor: context.appTheme.white,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(context.radius(10)),
          child: const AppBackButton(),
        ),
        centerTitle: true,
        title: Text(
          'RFQ History',
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
      ),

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
    return BlocBuilder<RfqBloc, RfqState>(
      buildWhen: (previous, current) {
        return previous.rfqHistory != current.rfqHistory ||
            previous.rfqHistoryLoading != current.rfqHistoryLoading ||
            previous.rfqHistoryError != current.rfqHistoryError;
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

        return RefreshIndicator(
          onRefresh: () async {
            context.read<RfqBloc>().add(const LoadRfqHistory());
          },
          child: SafeArea(
            top: false,
            child: ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1.5),
                context.wp(5),
                context.hp(4),
              ),
              itemCount:
                  state.rfqHistory.length + (state.isPaginationLoading ? 1 : 0),
              separatorBuilder: (_, __) {
                return SizedBox(height: context.hp(1.5));
              },
              itemBuilder: (context, index) {
                if (index == state.rfqHistory.length) {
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
                final rfq = state.rfqHistory[index];

                return RfqHistoryCard(rfq: rfq);
              },
            ),
          ),
        );
      },
    );
  }
}
