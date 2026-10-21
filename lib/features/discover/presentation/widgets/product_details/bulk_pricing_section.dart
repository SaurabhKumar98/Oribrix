import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/product_details/product_details_bulk_quantity_selector.dart';

String _money(double value) {
  return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
}

class BulkPricingSection extends StatelessWidget {
  const BulkPricingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final bulkPricing = state.product?.bulkPricing ?? [];
        final itemCount = state.product?.itemCount ?? 0;
        final double sellingPrice =
            double.tryParse('${state.product?.sellingPrice ?? 0}') ?? 0.0;

        if (bulkPricing.isEmpty) {
          return const SizedBox.shrink();
        }

        int? appliedMinQty;
        for (final b in bulkPricing) {
          if (itemCount >= b.minQty &&
              (appliedMinQty == null || b.minQty > appliedMinQty)) {
            appliedMinQty = b.minQty;
          }
        }

        final rows = <Widget>[];
        for (int index = 0; index < bulkPricing.length; index++) {
          final bulk = bulkPricing[index];
          final bool unlocked = bulk.minQty == appliedMinQty;
          final bool superseded = !unlocked && itemCount >= bulk.minQty;
          final int remaining = bulk.minQty - itemCount;
          final bool isActive = unlocked && itemCount % bulk.minQty == 0;
          final double bulkPrice = double.tryParse('${bulk.price}') ?? 0.0;

          if (index != 0) {
            rows.add(
              Divider(
                height: 1,
                thickness: 1,
                color: context.appTheme.border.withValues(alpha: 0.5),
              ),
            );
          }

          rows.add(
            _TierRow(
              minQty: bulk.minQty,
              price: bulkPrice,
              saving: sellingPrice - bulkPrice,
              unlocked: unlocked,
              superseded: superseded,
              remaining: remaining,
              selector: ProductDetailsBulkQuantitySelector(
                bulkCount: bulk.minQty,
                isActive: isActive,
                onActivate: () {},
              ),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(2),
            context.wp(4),
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ProductSectionTitle(
                title: 'Bulk pricing',
                subtitle: 'Buy more, pay less per unit',
              ),
              SizedBox(height: context.hp(1.4)),
              ProductCard(
                padding: EdgeInsets.zero,
                child: Column(children: rows),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TierRow extends StatelessWidget {
  final int minQty;
  final double price;
  final double saving;
  final bool unlocked;
  final bool superseded;
  final int remaining;
  final Widget selector;

  const _TierRow({
    required this.minQty,
    required this.price,
    required this.saving,
    required this.unlocked,
    required this.superseded,
    required this.remaining,
    required this.selector,
  });

  @override
  Widget build(BuildContext context) {
    final String status = unlocked
        ? 'Bulk price applied'
        : superseded
        ? 'Better tier applied'
        : 'Add $remaining more to unlock';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      color: unlocked
          ? kProductSuccess.withValues(alpha: 0.07)
          : Colors.transparent,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.5),
        vertical: context.hp(1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Buy $minQty or more',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.textPrimary,
                        ),
                      ),
                    ),
                    if (unlocked) ...[
                      SizedBox(width: context.wp(1.2)),
                      Icon(
                        Icons.check_circle_rounded,
                        size: context.sp(16),
                        color: kProductSuccess,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: context.hp(0.5)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '₹${_money(price)}',
                      style: TextStyle(
                        fontSize: context.sp(19),
                        fontWeight: FontWeight.w800,
                        color: context.appTheme.primary,
                      ),
                    ),
                    SizedBox(width: context.wp(1)),
                    Text(
                      'per unit',
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w500,
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (saving > 0)
                  Padding(
                    padding: EdgeInsets.only(top: context.hp(0.3)),
                    child: Text(
                      'Save ₹${_money(saving)} per unit',
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w700,
                        color: kProductSuccess,
                      ),
                    ),
                  ),
                SizedBox(height: context.hp(0.3)),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w500,
                    color: unlocked
                        ? kProductSuccess
                        : context.appTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: context.wp(3)),
          SizedBox(width: context.wp(34), child: selector),
        ],
      ),
    );
  }
}