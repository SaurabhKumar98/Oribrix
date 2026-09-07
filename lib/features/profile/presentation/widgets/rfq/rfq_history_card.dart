import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/core/utils/url_launcher.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_product_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_payment_method_sheet.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

class RfqHistoryCard extends StatelessWidget {
  final RfqHistory rfq;
  final RfqState state;

  const RfqHistoryCard({super.key, required this.rfq, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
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
                fontSize: context.sp(18),
                fontWeight: FontWeight.w700,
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

          if (rfq.adminRemarks.isNotEmpty) ...[
            SizedBox(height: context.hp(0.8)),
            _buildNotes(context),
          ],

          if (rfq.document.trim().isNotEmpty) ...[
            SizedBox(height: context.hp(1.2)),
            _buildDocument(context),
          ],
          if (rfq.quotedAmount != 0) ...[
            SizedBox(height: context.hp(1.2)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(1),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.primary,
                borderRadius: BorderRadius.circular(context.radius(15)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quoted Amount',
                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.white,
                          ),
                        ),
                        SizedBox(height: context.hp(0.3)),
                        Text(
                          '₹${rfq.quotedAmount}',
                          style: TextStyle(
                            fontSize: context.sp(18),
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: context.wp(3)),

                  rfq.status.toUpperCase() == 'ORDER_PLACED'
                      ? SizedBox()
                      : SizedBox(
                          height: context.hp(4),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.appTheme.black,
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(4),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.radius(12),
                                ),
                              ),
                            ),
                            onPressed: state.isOrderPlacing
                                ? null
                                : () {
                                    debugPrint('RFQ Id: ${rfq.id}');
                                    debugPrint(
                                      'Quoted Amount: ${rfq.quotedAmount}',
                                    );

                                    final rfqBloc = context.read<RfqBloc>();

                                    rfqPaymentMethodSheet(
                                      context,
                                      rfqBloc,
                                      rfq.id,
                                      rfq.quotedAmount.toDouble(),
                                    );
                                  },
                            child: state.isOrderPlacing
                                ? SizedBox(
                                    height: context.sp(16),
                                    width: context.sp(16),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: context.appTheme.white,
                                    ),
                                  )
                                : Text(
                                    'Place Order',
                                    style: TextStyle(
                                      fontSize: context.sp(13),
                                      color: context.appTheme.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Need By :',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: context.sp(13),
            color: context.appTheme.textSecondary,
          ),
        ),

        SizedBox(width: context.wp(1)),

        Expanded(
          child: Text(
            rfq.needBy != null
                ? DateFormatter.formatDate(rfq.needBy!.toIso8601String())
                : 'Not specified',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: context.sp(14),
              color: context.appTheme.textPrimary,
            ),
          ),
        ),

        _buildStatus(context),
      ],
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
        rfq.status,
        style: TextStyle(
          fontSize: context.sp(12),
          fontWeight: FontWeight.bold,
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
            size: context.sp(20),
            color: context.appTheme.textSecondary,
          ),
          SizedBox(width: context.wp(2)),
          Text(
            'No delivery address',
            style: TextStyle(
              fontSize: context.sp(15),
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
            fontSize: context.sp(13),
            fontWeight: FontWeight.bold,
            color: context.appTheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildNotes(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.notes_outlined,
            size: context.sp(20),
            color: context.appTheme.textSecondary,
          ),

          SizedBox(width: context.wp(2)),

          Expanded(
            child: Text(
              rfq.adminRemarks,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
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
              size: context.sp(21),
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
                    fontSize: context.sp(14),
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
                size: context.sp(20),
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
