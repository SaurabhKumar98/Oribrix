import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_history_product_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

class RfqHistoryCard extends StatelessWidget {
  final RfqHistory rfq;

  const RfqHistoryCard({super.key, required this.rfq});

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

          if (rfq.notes.isNotEmpty) ...[
            SizedBox(height: context.hp(0.8)),

            _buildNotes(context),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormatter.formatDate2(rfq.createdAt),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: context.sp(14),
            color: context.appTheme.textSecondary,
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
        sectionTitle(context, "Products", required: false),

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
              rfq.notes,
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

  Color _statusColor(BuildContext context) {
    switch (rfq.status.toUpperCase()) {
      case 'APPROVED':
        return Colors.green;

      case 'REJECTED':
        return Colors.red;

      case 'COMPLETED':
        return Colors.blue;

      case 'CANCELLED':
        return Colors.grey;

      case 'PENDING':
      default:
        return Colors.orange;
    }
  }
}
