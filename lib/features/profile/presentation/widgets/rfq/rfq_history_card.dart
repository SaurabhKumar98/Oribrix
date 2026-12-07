import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/url_launcher.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_edit_sheet.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_product_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_payment_method_sheet.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

class RfqHistoryCard extends StatelessWidget {
  final RfqHistory rfq;
  final RfqState state;

  const RfqHistoryCard({super.key, required this.rfq, required this.state});

  @override
  Widget build(BuildContext context) {
    final orderId = rfq.orderId.trim();

    return GestureDetector(
      onTap: orderId.isEmpty
          ? null
          : () => context.push(AppRoutes.orderDetails, extra: orderId),
      child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rfq.rfqId.isNotEmpty) ...[
            Text(
              rfq.rfqId,
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.bold,
                color: context.appTheme.primary,
              ),
            ),
            SizedBox(height: context.hp(1)),
          ],

          _buildAddress(context),

          if (rfq.products.isNotEmpty) ...[
            SizedBox(height: context.hp(1.5)),
            _buildProductsHeader(context),
            SizedBox(height: context.hp(1)),

            ...rfq.products.map((product) {
              return Padding(
                padding: EdgeInsets.only(bottom: context.hp(0.8)),
                child: RfqHistoryProductItem(product: product),
              );
            }),
          ],

          SizedBox(height: context.hp(0.5)),

          _buildHeader(context),

          if (rfq.notes.trim().isNotEmpty) ...[
            SizedBox(height: context.hp(0.8)),
            _buildInfo(
              context,
              title: 'Your Request / Message',
              message: rfq.notes.trim(),
            ),
          ],

          if (rfq.adminQuoteTotal > 0) ...[
            SizedBox(height: context.hp(0.8)),
            _buildInfo(
              context,
              title: 'Admin quoted',
              message: '₹${rfq.adminQuoteTotal.toStringAsFixed(2)}',
            ),
          ],

          if (rfq.adminRemarks.trim().isNotEmpty) ...[
            SizedBox(height: context.hp(0.8)),
            _buildInfo(
              context,
              title: _isRejected ? 'Rejection reason' : 'Message from OriBrix',
              message: rfq.adminRemarks.trim(),
              emphasis: _isRejected,
            ),
          ],

          if (_isPending) ...[
            SizedBox(height: context.hp(1.2)),
            SizedBox(
              width: double.infinity,
              height: context.hp(4.6),
              child: OutlinedButton(
                onPressed: () => _editRequest(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.appTheme.primary,
                  side: BorderSide(color: context.appTheme.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                ),
                child: Text(
                  'Edit request',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],

          if (_showOrderAction) ...[
            SizedBox(height: context.hp(1.2)),
            SizedBox(
              width: double.infinity,
              height: context.hp(4.8),
              child: ElevatedButton(
                onPressed: _canPlaceOrder && !state.isOrderPlacing
                    ? () {
                        rfqPaymentMethodSheet(
                          context,
                          context.read<RfqBloc>(),
                          rfq.cartRfqId,
                          rfq.adminQuoteTotal > 0
                              ? rfq.adminQuoteTotal
                              : rfq.quotedAmount.toDouble(),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.appTheme.primary,
                  disabledBackgroundColor: context.appTheme.border,
                  foregroundColor: context.appTheme.white,
                  disabledForegroundColor: context.appTheme.textSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                ),
                child: state.isOrderPlacing && _canPlaceOrder
                    ? SizedBox(
                        height: context.sp(16),
                        width: context.sp(16),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.appTheme.white,
                        ),
                      )
                    : Text(
                        rfq.isExpired ? 'Quotation Expired' : 'Place Order',
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],

          if (rfq.canDelete) ...[
            SizedBox(height: context.hp(1)),
            SizedBox(
              width: double.infinity,
              height: context.hp(4.6),
              child: OutlinedButton(
                onPressed: state.isUpdating
                    ? null
                    : () => _confirmDelete(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.appTheme.error,
                  side: BorderSide(color: context.appTheme.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                ),
                child: Text(
                  'Delete',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],

          if (rfq.document.trim().isNotEmpty) ...[
            SizedBox(height: context.hp(1.2)),
            _buildDocument(context),
          ],
        ],
      ),
    ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final expiry = rfq.expiryLabel;
    final orderStatus = rfq.orderStatus.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (expiry != null)
          Flexible(child: _buildExpiry(context, expiry)),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (rfq.status.toUpperCase() != 'ORDER_PLACED')
              _buildStatus(context),
            if (rfq.status.toUpperCase() == 'ORDER_PLACED' &&
                orderStatus.isNotEmpty)
              _buildOrderStatus(context, orderStatus),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderStatus(BuildContext context, String orderStatus) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(0.6),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.navy.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Text(
        orderStatus,
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w700,
          color: context.appTheme.navy,
        ),
      ),
    );
  }

  Widget _buildExpiry(BuildContext context, String label) {
    final expired = rfq.isExpired;
    final color = expired ? context.appTheme.error : Colors.orange.shade800;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(0.6),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(0.6),
      ),
      decoration: BoxDecoration(
        color: _statusColor(context).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Text(
        rfq.status.toUpperCase(),
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: FontWeight.w600,
          color: _statusColor(context),
        ),
      ),
    );
  }

  Widget _buildAddress(BuildContext context) {
    final address = rfq.address;

    if (address == null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.location_off_outlined,
            size: context.sp(16),
            color: context.appTheme.textSecondary,
          ),
          SizedBox(width: context.wp(2)),
          Text(
            'No delivery address',
            style: TextStyle(
              fontSize: context.sp(13),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: context.sp(22),
            color: context.appTheme.primary,
          ),

          SizedBox(width: context.wp(2)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  address.addressType,
                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(0.3)),

                Text(
                  address.address,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsHeader(BuildContext context) {
    return Row(
      children: [
        sectionTitle(context, 'Products', required: false),

        const Spacer(),

        Text(
          '${rfq.products.length} item${rfq.products.length == 1 ? '' : 's'}',
          style: TextStyle(
            fontSize: context.sp(12),
            fontWeight: FontWeight.bold,
            color: context.appTheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfo(
    BuildContext context, {
    required String title,
    required String message,
    bool emphasis = false,
  }) {
    final color = emphasis
        ? context.appTheme.error
        : context.appTheme.textSecondary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: emphasis
            ? context.appTheme.error.withValues(alpha: 0.08)
            : context.appTheme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w700,
              color: emphasis
                  ? context.appTheme.error
                  : context.appTheme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.3)),
          Text(
            message,
            style: TextStyle(
              fontSize: context.sp(12),
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocument(BuildContext context) {
    final document = rfq.document.trim();
    final hasDocument = document.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1.5),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        border: Border.all(color: context.appTheme.border),
        borderRadius: BorderRadius.circular(context.radius(12)),
      ),
      child: Row(
        children: [
          Container(
            width: context.wp(11),
            height: context.wp(11),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.border.withValues(alpha: 0.4),
            ),
            child: Icon(
              Icons.description_outlined,
              size: context.sp(16),
              color: hasDocument
                  ? context.appTheme.primary
                  : context.appTheme.textSecondary,
            ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Document',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: context.wp(2)),

          GestureDetector(
            onTap: hasDocument ? () => openDocument(context, document) : null,
            child: Container(
              width: context.wp(10),
              height: context.wp(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasDocument
                    ? context.appTheme.primary.withValues(alpha: 0.1)
                    : context.appTheme.border.withValues(alpha: 0.4),
              ),
              child: Icon(
                hasDocument ? Icons.visibility : Icons.visibility_off,
                size: context.sp(16),
                color: hasDocument
                    ? context.appTheme.primary
                    : context.appTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _isPending => rfq.status.toUpperCase() == 'PENDING';

  bool get _isAccepted => rfq.status.toUpperCase() == 'ACCEPTED';

  bool get _isRejected => rfq.status.toUpperCase() == 'REJECTED';

  bool get _isPaymentPending =>
      rfq.status.toUpperCase() == 'PAYMENT_PENDING';

  bool get _canPlaceOrder =>
      (_isAccepted || _isPaymentPending) && !rfq.isExpired;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete quotation?'),
          content: const Text('Are you sure you want to delete this quotation?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    context.read<RfqBloc>().add(DeleteRfq(rfq.cartRfqId));
  }

  bool get _showOrderAction =>
      _canPlaceOrder || ((_isAccepted || _isPaymentPending) && rfq.isExpired);

  Future<void> _editRequest(BuildContext context) async {
    final updated = await showRfqEditSheet(context, rfq);
    if (updated != true || !context.mounted) return;

    final bloc = context.read<RfqBloc>();
    final id = rfq.id.isNotEmpty ? rfq.id : rfq.rfqId;
    if (bloc.state.rfqDetail != null && id.isNotEmpty) {
      bloc.add(LoadRfqDetail(id));
    } else {
      bloc.add(const LoadRfqHistory());
    }
  }

  Color _statusColor(BuildContext context) {
    switch (rfq.status.toUpperCase()) {
      case 'PENDING':
        return Colors.orange;

      case 'UNDER REVIEW':
        return Colors.blue;

      case 'QUOTED':
        return Colors.purple;

      case 'ACCEPTED':
        return Colors.green;

      case 'REJECTED':
        return Colors.red;

      case 'EXPIRED':
        return Colors.grey;

      case 'ORDER_PLACED':
        return Colors.black;

      default:
        return context.appTheme.textSecondary;
    }
  }
}
