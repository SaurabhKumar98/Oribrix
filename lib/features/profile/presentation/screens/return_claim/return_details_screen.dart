import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';

class ReturnDetailsScreen extends StatelessWidget {
  final ReturnHistoryModel item;

  const ReturnDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final pickup = item.pickupAddress;

    return Scaffold(
      backgroundColor: theme.background,
      appBar: const AppAppBar(title: 'Return Details'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(1.2),
          context.wp(4),
          context.hp(4),
        ),
        children: [
          _HeroCard(item: item),
          SizedBox(height: context.hp(1.6)),
          if (item.reason.trim().isNotEmpty ||
              item.comments.trim().isNotEmpty) ...[
            _InfoSection(
              title: 'Return reason',
              child: _ReasonBody(item: item),
            ),
            SizedBox(height: context.hp(1.6)),
          ],
          if (item.images.isNotEmpty) ...[
            _InfoSection(
              title: 'Photos',
              child: _PhotosRow(images: item.images),
            ),
            SizedBox(height: context.hp(1.6)),
          ],
          if (item.trackingTimeline.isNotEmpty) ...[
            _InfoSection(
              title: 'Tracking',
              child: _TimelineBody(steps: item.trackingTimeline),
            ),
            SizedBox(height: context.hp(1.6)),
          ],
          if (pickup != null && pickup.formattedAddress.isNotEmpty) ...[
            _InfoSection(
              title: 'Pickup address',
              child: _AddressBody(address: pickup),
            ),
            SizedBox(height: context.hp(1.6)),
          ],
          if (item.adminComments.trim().isNotEmpty)
            _InfoSection(
              title: 'Update from support',
              child: Text(
                item.adminComments,
                style: TextStyle(
                  fontSize: context.sp(13.5),
                  height: 1.45,
                  color: theme.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final ReturnHistoryModel item;

  const _HeroCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final product = item.productId;
    final requestedOn = item.createdAt != null
        ? DateFormatter.formatDate2(item.createdAt)
        : item.displayDateTime;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: theme.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.returnId,
                      style: TextStyle(
                        fontSize: context.sp(17),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (item.orderId.trim().isNotEmpty) ...[
                      SizedBox(height: context.hp(0.25)),
                      Text(
                        'Order ${item.orderId}',
                        style: TextStyle(
                          fontSize: context.sp(12.5),
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _StatusChip(status: item.displayStatus),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
            child: Divider(
              height: 1,
              color: theme.border.withValues(alpha: 0.7),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(12)),
                child: product.thumbnail.trim().isEmpty
                    ? Container(
                        width: context.wp(16),
                        height: context.wp(16),
                        color: theme.background,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: context.sp(18),
                          color: theme.textSecondary,
                        ),
                      )
                    : AppCachedImage(
                        imageUrl: product.thumbnail,
                        width: context.wp(16),
                        height: context.wp(16),
                        fit: BoxFit.cover,
                      ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(14.5),
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: theme.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.7)),
                    Text(
                      [
                        'Qty ${item.returnQuantity}',
                        if (product.unit.trim().isNotEmpty) product.unit,
                        if (item.vendorProductId.price != null)
                          '₹${item.vendorProductId.price!.toStringAsFixed(0)}',
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                      ),
                    ),
                    if (requestedOn != null) ...[
                      SizedBox(height: context.hp(0.55)),
                      Text(
                        'Requested $requestedOn',
                        style: TextStyle(
                          fontSize: context.sp(12),
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _InfoSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(1.6),
        context.wp(4),
        context.hp(1.8),
      ),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: theme.border.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(1.2)),
          child,
        ],
      ),
    );
  }
}

class _ReasonBody extends StatelessWidget {
  final ReturnHistoryModel item;

  const _ReasonBody({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.reason.trim().isNotEmpty)
          Text(
            item.reason,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              height: 1.4,
              color: theme.textPrimary,
            ),
          ),
        if (item.comments.trim().isNotEmpty) ...[
          if (item.reason.trim().isNotEmpty) SizedBox(height: context.hp(0.7)),
          Text(
            item.comments,
            style: TextStyle(
              fontSize: context.sp(13),
              height: 1.45,
              color: theme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _PhotosRow extends StatelessWidget {
  final List<String> images;

  const _PhotosRow({required this.images});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return SizedBox(
      height: context.wp(22),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, __) => SizedBox(width: context.wp(2.5)),
        itemBuilder: (context, index) {
          return Container(
            width: context.wp(22),
            height: context.wp(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radius(12)),
              border: Border.all(color: theme.border.withValues(alpha: 0.8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: AppCachedImage(
              imageUrl: images[index],
              width: context.wp(22),
              height: context.wp(22),
              fit: BoxFit.cover,
            ),
          );
        },
      ),
    );
  }
}

class _TimelineBody extends StatelessWidget {
  final List<ReturnTrackingStepModel> steps;

  const _TimelineBody({required this.steps});

  @override
  Widget build(BuildContext context) {
    final activeIndex = steps.indexWhere((s) => !s.isCompleted);

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            step: steps[i],
            isLast: i == steps.length - 1,
            isActive: activeIndex == i,
            nextCompleted: i + 1 < steps.length && steps[i + 1].isCompleted,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final ReturnTrackingStepModel step;
  final bool isLast;
  final bool isActive;
  final bool nextCompleted;

  const _TimelineRow({
    required this.step,
    required this.isLast,
    required this.isActive,
    required this.nextCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final done = step.isCompleted;
    final accent = done
        ? theme.success
        : isActive
        ? theme.primary
        : theme.border;
    final title = step.title.trim().isNotEmpty
        ? step.title
        : step.stage.replaceAll('_', ' ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: context.wp(7),
            child: Column(
              children: [
                Container(
                  width: context.wp(5.5),
                  height: context.wp(5.5),
                  decoration: BoxDecoration(
                    color: done ? theme.success : theme.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: accent, width: 2),
                  ),
                  child: done
                      ? Icon(
                          Icons.check_rounded,
                          size: context.sp(11),
                          color: Colors.white,
                        )
                      : isActive
                      ? Center(
                          child: Container(
                            width: context.wp(1.8),
                            height: context.wp(1.8),
                            decoration: BoxDecoration(
                              color: theme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: EdgeInsets.symmetric(vertical: context.hp(0.35)),
                      color: done && nextCompleted
                          ? theme.success.withValues(alpha: 0.7)
                          : theme.border.withValues(alpha: 0.75),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.wp(2.5)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : context.hp(1.6)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: context.sp(13.5),
                      fontWeight: FontWeight.w700,
                      color: done || isActive
                          ? theme.textPrimary
                          : theme.textSecondary,
                    ),
                  ),
                  if (step.displayDateTime != null) ...[
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      step.displayDateTime!,
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w600,
                        color: theme.primary,
                      ),
                    ),
                  ],
                  if (step.description.trim().isNotEmpty) ...[
                    SizedBox(height: context.hp(0.3)),
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: context.sp(12),
                        height: 1.35,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressBody extends StatelessWidget {
  final ReturnAddressModel address;

  const _AddressBody({required this.address});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: context.wp(9),
          height: context.wp(9),
          decoration: BoxDecoration(
            color: theme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(context.radius(10)),
          ),
          child: Icon(
            Icons.location_on_outlined,
            size: context.sp(18),
            color: theme.primary,
          ),
        ),
        SizedBox(width: context.wp(3)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (address.fullName.trim().isNotEmpty)
                Text(
                  address.fullName,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
              if (address.mobileNo.trim().isNotEmpty) ...[
                SizedBox(height: context.hp(0.2)),
                Text(
                  address.mobileNo,
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    fontWeight: FontWeight.w500,
                    color: theme.textSecondary,
                  ),
                ),
              ],
              SizedBox(height: context.hp(0.55)),
              Text(
                address.formattedAddress,
                style: TextStyle(
                  fontSize: context.sp(13),
                  height: 1.4,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.8),
        vertical: context.hp(0.55),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radius(20)),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context) {
    switch (status.toUpperCase()) {
      case 'PENDING':
      case 'PENDING_APPROVAL':
      case 'RETURN_REQUESTED':
        return Colors.orange;
      case 'APPROVED':
      case 'REFUNDED':
      case 'RESOLVED':
        return Colors.green;
      case 'REJECTED':
        return Colors.red;
      case 'PICKUP_SCHEDULED':
      case 'SCHEDULED':
        return Colors.blue;
      case 'PICKED_UP':
        return Colors.indigo;
      case 'DELIVERED_TO_WAREHOUSE':
      case 'RECEIVED':
        return Colors.teal;
      case 'ESCALATED':
        return Colors.deepOrange;
      default:
        return context.appTheme.primary;
    }
  }
}
