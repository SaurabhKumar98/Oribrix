import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_bloc.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_state.dart';
import 'package:housizy/features/rmc/presentation/widgets/rmc_status_chip.dart';

class RmcRequestsScreen extends StatelessWidget {
  final String? highlightLeadId;

  const RmcRequestsScreen({super.key, this.highlightLeadId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RmcLeadsBloc(sl<RmcRepository>())..add(const RmcLeadsStarted()),
      child: _RmcRequestsView(highlightLeadId: highlightLeadId?.trim() ?? ''),
    );
  }
}

class _RmcRequestsView extends StatefulWidget {
  final String highlightLeadId;

  const _RmcRequestsView({required this.highlightLeadId});

  @override
  State<_RmcRequestsView> createState() => _RmcRequestsViewState();
}

class _RmcRequestsViewState extends State<_RmcRequestsView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 300) return;
    final bloc = context.read<RmcLeadsBloc>();
    final state = bloc.state;
    if (!state.isLoading &&
        !state.isRefreshing &&
        !state.isPaginationLoading &&
        state.hasMore) {
      bloc.add(const RmcLeadsLoadMore());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final bloc = context.read<RmcLeadsBloc>();
    bloc.add(const RmcLeadsRefreshed());
    await bloc.stream.firstWhere(
      (state) => !state.isRefreshing && !state.isLoading,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      appBar: const AppAppBar(title: 'RMC requests'),
      body: BlocConsumer<RmcLeadsBloc, RmcLeadsState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.errorMessage.isNotEmpty &&
            current.leads.isNotEmpty,
        listener: (context, state) {
          AppToast.error(context, state.errorMessage);
        },
        builder: (context, state) {
          if (state.isLoading && state.leads.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage.isNotEmpty && state.leads.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<RmcLeadsBloc>().add(
                          const RmcLeadsStarted(),
                        );
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: context.appTheme.primary,
            backgroundColor: context.appTheme.background,
            onRefresh: _refresh,
            child: ListView.builder(
              controller: state.leads.isEmpty ? null : _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(1.5),
                context.wp(4),
                context.hp(3),
              ),
              itemCount: state.leads.isEmpty
                  ? 2
                  : state.leads.length +
                        1 +
                        (state.isPaginationLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == 0) return const _HistoryIntro();
                if (state.leads.isEmpty) return const _EmptyRequests();
                final leadIndex = index - 1;
                if (leadIndex == state.leads.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: context.hp(2)),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                  );
                }
                final lead = state.leads[leadIndex];
                return Padding(
                  padding: EdgeInsets.only(bottom: context.hp(1.4)),
                  child: _LeadCard(
                    lead: lead,
                    highlighted:
                        widget.highlightLeadId.isNotEmpty &&
                        lead.id == widget.highlightLeadId,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _HistoryIntro extends StatelessWidget {
  const _HistoryIntro();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.hp(1.4)),
      child: Text(
        'Pending, in progress, and successful requests stay here. The Oribrix RMC team follows up by phone, WhatsApp, or site visit.',
        style: TextStyle(
          fontSize: context.sp(13),
          height: 1.4,
          color: context.appTheme.textSecondary,
        ),
      ),
    );
  }
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.hp(6)),
      child: Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: context.sp(36),
            color: context.appTheme.navy,
          ),
          SizedBox(height: context.hp(1)),
          Text(
            'No quote requests yet',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w800,
              color: context.appTheme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.6)),
          Text(
            'When you request a quote, it will show up here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(13),
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadCard extends StatelessWidget {
  final RmcLead lead;
  final bool highlighted;

  const _LeadCard({required this.lead, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final details = [
      if (lead.grade.isNotEmpty) lead.grade,
      formatRmcQuantity(lead.quantity, lead.quantityUnit),
      if (lead.pump.isNotEmpty) lead.pump,
    ].where((item) => item.trim().isNotEmpty).join(' · ');
    final contact = [
      lead.contactName,
      lead.contactMobile,
    ].where((item) => item.trim().isNotEmpty).join(' · ');

    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(
          color: highlighted ? theme.primary : theme.border,
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  lead.listingName.isEmpty
                      ? 'Ready-mix request'
                      : lead.listingName,
                  style: TextStyle(
                    fontSize: context.sp(15.5),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: context.wp(2)),
              RmcStatusChip(status: lead.status),
            ],
          ),
          if (details.isNotEmpty) ...[
            SizedBox(height: context.hp(0.8)),
            Text(
              details,
              style: TextStyle(
                fontSize: context.sp(13.5),
                fontWeight: FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ],
          if (lead.pourDate.isNotEmpty) ...[
            SizedBox(height: context.hp(0.45)),
            Text(
              'Pour date ${formatPourDate(lead.pourDate)}',
              style: TextStyle(
                fontSize: context.sp(12.5),
                color: theme.textSecondary,
              ),
            ),
          ],
          if (lead.siteAddress.isNotEmpty) ...[
            SizedBox(height: context.hp(0.45)),
            Text(
              lead.siteAddress,
              style: TextStyle(
                fontSize: context.sp(12.5),
                height: 1.35,
                color: theme.textSecondary,
              ),
            ),
          ],
          if (contact.isNotEmpty) ...[
            SizedBox(height: context.hp(0.45)),
            Text(
              contact,
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w600,
                color: theme.textSecondary,
              ),
            ),
          ],
          if (lead.createdAt.isNotEmpty) ...[
            SizedBox(height: context.hp(0.7)),
            Text(
              DateFormatter.formatDate(lead.createdAt),
              style: TextStyle(
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w600,
                color: theme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
