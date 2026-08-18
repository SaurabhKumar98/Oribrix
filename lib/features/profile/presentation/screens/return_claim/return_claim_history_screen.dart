import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';

class ReturnHistoryScreen extends StatelessWidget {
  const ReturnHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReturnClaimBloc(
        sl<ReturnClaimRepository>(),
        orderId: '',
        itemId: '',
        vendorProductId: '',
        maxQuantity: 1,
      )..add(const ReturnHistoryRequested()),
      child: const _ReturnHistoryView(),
    );
  }
}

class _ReturnHistoryView extends StatelessWidget {
  const _ReturnHistoryView();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        context.go(AppRoutes.dashboard, extra: 4);
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(
            title: 'Return History',
            onBackTap: () {
              context.go(AppRoutes.dashboard, extra: 4);
            },
          ),
          body: BlocBuilder<ReturnClaimBloc, ReturnClaimState>(
            builder: (context, state) {
              if (state.isHistoryLoading && state.returnHistory.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
        
              if (state.historyErrorMessage != null &&
                  state.returnHistory.isEmpty) {
                return _ErrorView(
                  message: state.historyErrorMessage!,
                  onRetry: () {
                    context.read<ReturnClaimBloc>().add(
                      const ReturnHistoryRequested(),
                    );
                  },
                );
              }
        
              if (state.returnHistory.isEmpty) {
                return _EmptyView();
              }
        
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<ReturnClaimBloc>().add(
                    const ReturnHistoryRequested(),
                  );
        
                  await context.read<ReturnClaimBloc>().stream.firstWhere(
                    (state) => !state.isHistoryLoading,
                  );
                },
                child: ListView.separated(
                  padding: EdgeInsets.all(context.wp(4)),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: state.returnHistory.length,
                  separatorBuilder: (_, __) {
                    return SizedBox(height: context.hp(1.5));
                  },
                  itemBuilder: (context, index) {
                    final item = state.returnHistory[index];
        
                    return _ReturnHistoryCard(item: item);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReturnHistoryCard extends StatelessWidget {
  final ReturnHistoryModel item;

  const _ReturnHistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: context.wp(11),
                height: context.wp(11),
                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(context.radius(12)),
                ),
                child: Icon(
                  Icons.assignment_return_outlined,
                  size: context.sp(21),
                  color: context.appTheme.primary,
                ),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RETURN ID',
                      style: TextStyle(
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.w600,
                        letterSpacing: .8,
                        color: context.appTheme.textSecondary,
                      ),
                    ),

                    SizedBox(height: context.hp(.3)),

                    Text(
                      item.returnId,
                      style: TextStyle(
                        fontSize: context.sp(18),
                        fontWeight: FontWeight.w800,
                        letterSpacing: .2,
                        color: context.appTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: context.hp(2)),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(16)),
                child: Image.network(
                  item.productId.thumbnail,
                  width: context.wp(23),
                  height: context.wp(23),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      width: context.wp(23),
                      height: context.wp(23),
                      color: context.appTheme.border,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: context.sp(24),
                        color: context.appTheme.textSecondary,
                      ),
                    );
                  },
                ),
              ),

              SizedBox(width: context.wp(3.5)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productId.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(17),
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: context.appTheme.primary,
                      ),
                    ),

                    SizedBox(height: context.hp(1.2)),

                    _StatusChip(status: item.status),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: context.hp(1.8)),

          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(3),
              vertical: context.hp(1),
            ),
            decoration: BoxDecoration(
              color: context.appTheme.background,
              borderRadius: BorderRadius.circular(context.radius(12)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: context.sp(14),
                  color: context.appTheme.primary,
                ),

                SizedBox(width: context.wp(2)),

                Text(
                  'Requested on : ',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: context.appTheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: context.wp(2)),

                Text(
                  DateFormatter.formatDate2(item.createdAt),
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          if (item.images.isNotEmpty) ...[
            SizedBox(height: context.hp(1.8)),

            Text(
              'PHOTO EVIDENCE',
              style: TextStyle(
                fontSize: context.sp(10),
                fontWeight: FontWeight.w700,
                letterSpacing: .8,
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(.8)),

            SizedBox(
              height: context.wp(20),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: item.images.length,
                separatorBuilder: (_, __) {
                  return SizedBox(width: context.wp(2));
                },
                itemBuilder: (context, index) {
                  return Container(
                    width: context.wp(20),
                    height: context.wp(20),
                    padding: EdgeInsets.all(context.wp(.5)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(14)),
                      border: Border.all(
                        color: context.appTheme.border,
                        width: 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                      child: AppCachedImage(imageUrl: item.images[index]),
                    ),
                  );
                },
              ),
            ),
          ],

          if (item.adminComments.trim().isNotEmpty) ...[
            SizedBox(height: context.hp(1.8)),

            Text(
              'ADMIN RESPONSE',
              style: TextStyle(
                fontSize: context.sp(12),
                fontWeight: FontWeight.w700,
                letterSpacing: .8,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(.8)),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(context.wp(3)),
              decoration: BoxDecoration(
                color: context.appTheme.primary.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(context.radius(14)),
                border: Border.all(
                  color: context.appTheme.primary.withValues(alpha: .12),
                ),
              ),
              child: Text(
                item.adminComments,
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final statusText = status.replaceAll('_', ' ');

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.5),
        vertical: context.hp(.6),
      ),
      decoration: BoxDecoration(
        color: _statusColor(context).withValues(alpha: .10),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w700,
          color: _statusColor(context),
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context) {
    switch (status) {
      case 'PENDING_APPROVAL':
        return Colors.orange;

      case 'APPROVED':
        return Colors.green;

      case 'REJECTED':
        return Colors.red;

      case 'PICKUP_SCHEDULED':
        return Colors.blue;

      case 'PICKED_UP':
        return Colors.indigo;

      case 'RECEIVED':
        return Colors.teal;

      case 'REFUNDED':
        return Colors.green;

      case 'ESCALATED':
        return Colors.deepOrange;

      case 'RESOLVED':
        return Colors.green;

      default:
        return context.appTheme.primary;
    }
  }
}

class _EmptyView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_return_outlined,
              size: context.sp(60),
              color: context.appTheme.textSecondary,
            ),

            SizedBox(height: context.hp(2)),

            Text(
              'No Return Requests',
              style: TextStyle(
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
                color: context.appTheme.textPrimary,
              ),
            ),

            SizedBox(height: context.hp(.8)),

            Text(
              'You have not submitted any return or claim requests yet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(8)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: context.sp(55), color: Colors.red),

            SizedBox(height: context.hp(1.5)),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: context.sp(13),
                color: context.appTheme.textSecondary,
              ),
            ),

            SizedBox(height: context.hp(2)),

            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
