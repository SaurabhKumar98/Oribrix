import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/bulk_pricing_dialog.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';

String _price(double value) {
  return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
}

// ---------------------------------------------------------------------------
// Responsive sizing
//
// Cells narrower than [_compactBelow] (e.g. the 3-column home grid) use the
// COMPACT layout: ADD button floats on the image, no bottom strip, smaller
// type. Wider cells (2-column grids) use the FULL layout with the strip.
// ---------------------------------------------------------------------------
const double _compactBelow = 150;

bool _isCompact(double width) => width < _compactBelow;

double _imageHeight(double width) =>
    _isCompact(width) ? width * 0.9 : width * 0.85;

double _stripHeight(BuildContext context) => context.wp(8.4) + context.hp(1.2);

double _priceRowH(BuildContext c, bool compact) => c.sp(compact ? 20 : 24);
double _saveRowH(BuildContext c, bool compact) => c.sp(compact ? 13 : 14);
double _nameFs(BuildContext c, bool compact) => c.sp(compact ? 11.5 : 12.5);
double _nameH(BuildContext c, bool compact) => _nameFs(c, compact) * 1.25 * 2;
double _ratingRowH(BuildContext c, bool compact) => c.sp(compact ? 14 : 16);

double _textBlockHeight(BuildContext context, bool compact) {
  return context.hp(compact ? 0.9 : 1) +
      _priceRowH(context, compact) +
      context.hp(0.2) +
      _saveRowH(context, compact) +
      context.hp(0.3) +
      _nameH(context, compact) +
      context.hp(0.6) +
      _ratingRowH(context, compact) +
      context.hp(0.8);
}

/// Height of the whole card for a given cell width.
/// Use this as `mainAxisExtent` in grids so the cell fits the card exactly.
double discoverProductCardHeight(BuildContext context, double width) {
  final compact = _isCompact(width);

  return _imageHeight(width) +
      (compact ? 0 : _stripHeight(context)) +
      2 + // border
      _textBlockHeight(context, compact);
}

// ---------------------------------------------------------------------------
// Card
// ---------------------------------------------------------------------------
Widget discoverProductCard(
  BuildContext context,
  DiscoverProductModel product, {
  int? itemCount,
  bool isQuantityLoading = false,
  VoidCallback? onTap,
  VoidCallback? onIncrement,
  VoidCallback? onDecrement,
}) {
  final theme = context.appTheme;

  final bool hasBulkPricing = product.bulkPricing.isNotEmpty;
  final bool isBestSeller = product.isBestSeller;
  final bool isExpressDelivery = product.isExpressDelivery;

  final double rating = double.tryParse(product.rating) ?? 0.0;
  final int currentItemCount = itemCount ?? product.itemCount;

  final bool isBulkUnlocked =
      hasBulkPricing &&
      product.bulkPricing.any((bulk) => currentItemCount >= bulk.minQty);

  final double mrp = double.tryParse(product.mrp.toString()) ?? 0.0;
  final double selling = double.tryParse(product.sellingPrice.toString()) ?? 0.0;
  final bool hasDiscount = mrp > selling && mrp > 0;
  final int discount = hasDiscount ? ((mrp - selling) / mrp * 100).round() : 0;
  final bool outOfStock = product.stockQuantity <= 0;
  final bool lowStock = !outOfStock && product.stockQuantity <= 5;

  return LayoutBuilder(
    builder: (context, constraints) {
      final double width = constraints.maxWidth;
      final bool compact = _isCompact(width);

      final Widget addControl = _AddControl(
        compact: compact,
        isLoading: isQuantityLoading,
        itemCount: currentItemCount,
        stockQuantity: product.stockQuantity,
        onTap: onTap,
        onIncrement: onIncrement,
        onDecrement: onDecrement,
      );

      final Widget card = SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -----------------------------------------------------------------
            // IMAGE (+ strip in full layout)
            // -----------------------------------------------------------------
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: theme.white,
                borderRadius: BorderRadius.circular(context.radius(16)),
                border: Border.all(color: theme.border.withValues(alpha: 0.8)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: _imageHeight(width),
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: theme.background),
                        AppCachedImage(
                          imageUrl: product.thumbnail,
                          fit: BoxFit.cover,
                        ),
                        if (outOfStock)
                          Positioned.fill(
                            child: Container(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),

                        // top-left discount ribbon
                        if (hasDiscount)
                          Positioned(
                            top: 0,
                            left: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(compact ? 1.8 : 2.4),
                                vertical: context.hp(compact ? 0.35 : 0.5),
                              ),
                              decoration: BoxDecoration(
                                color: kProductSuccess,
                                borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(
                                    context.radius(12),
                                  ),
                                ),
                              ),
                              child: Text(
                                '$discount% OFF',
                                style: TextStyle(
                                  fontSize: context.sp(compact ? 8.5 : 10),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                        // top-right bulk badge
                        if (hasBulkPricing)
                          Positioned(
                            right: context.wp(1.4),
                            top: context.hp(0.6),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                showBulkPricingDialog(
                                  context,
                                  product,
                                  quantitySelectorBloc: context
                                      .read<QuantitySelectorBloc>(),
                                );
                              },
                              child: _bulkBadge(
                                context,
                                isUnlocked: isBulkUnlocked,
                                compact: compact,
                              ),
                            ),
                          ),

                        // bottom-left best-seller flame
                        if (isBestSeller)
                          Positioned(
                            left: context.wp(1.4),
                            bottom: context.hp(0.6),
                            child: _iconBadge(
                              context,
                              icon: Icons.local_fire_department_rounded,
                              color: theme.warning,
                            ),
                          ),

                        if (outOfStock)
                          Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: context.wp(2.4),
                                vertical: context.hp(0.5),
                              ),
                              decoration: BoxDecoration(
                                color: theme.black.withValues(alpha: 0.82),
                                borderRadius: BorderRadius.circular(
                                  context.radius(30),
                                ),
                              ),
                              child: Text(
                                'Out of stock',
                                style: TextStyle(
                                  fontSize: context.sp(compact ? 9.5 : 10.5),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                        // COMPACT: ADD floats on the image
                        if (compact && !outOfStock)
                          Positioned(
                            right: context.wp(1.6),
                            bottom: context.wp(1.6),
                            child: addControl,
                          ),
                      ],
                    ),
                  ),

                  // FULL: strip with brand / stock on the left, ADD on the right
                  if (!compact)
                    Container(
                      height: _stripHeight(context),
                      padding: EdgeInsets.symmetric(
                        horizontal: context.wp(2.4),
                      ),
                      decoration: BoxDecoration(
                        color: theme.white,
                        border: Border(
                          top: BorderSide(
                            color: theme.border.withValues(alpha: 0.8),
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              lowStock
                                  ? 'Only ${product.stockQuantity} left'
                                  : product.brandName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: context.sp(11),
                                fontWeight: FontWeight.w700,
                                color: lowStock
                                    ? Colors.orange.shade800
                                    : theme.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: context.wp(1.5)),
                          if (outOfStock)
                            Text(
                              'Sold out',
                              style: TextStyle(
                                fontSize: context.sp(11.5),
                                fontWeight: FontWeight.w700,
                                color: theme.textSecondary,
                              ),
                            )
                          else
                            addControl,
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // -----------------------------------------------------------------
            // TEXT BLOCK
            // -----------------------------------------------------------------
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(0.8),
                context.hp(compact ? 0.9 : 1),
                context.wp(0.8),
                context.hp(0.8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // price row (scales down instead of truncating)
                  SizedBox(
                    height: _priceRowH(context, compact),
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: hasDiscount ? context.wp(1.4) : 0,
                            ),
                            decoration: BoxDecoration(
                              color: hasDiscount
                                  ? theme.warning.withValues(alpha: 0.22)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '₹${_price(selling)}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: context.sp(compact ? 15 : 17),
                                fontWeight: FontWeight.w800,
                                color: theme.textPrimary,
                              ),
                            ),
                          ),
                          if (hasDiscount) ...[
                            SizedBox(width: context.wp(1.4)),
                            Text(
                              '₹${_price(mrp)}',
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: context.sp(compact ? 10.5 : 11.5),
                                fontWeight: FontWeight.w500,
                                color: theme.textSecondary,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: theme.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(0.2)),

                  // savings
                  SizedBox(
                    height: _saveRowH(context, compact),
                    child: hasDiscount
                        ? Text(
                            'Save ₹${_price(mrp - selling)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(compact ? 10 : 11),
                              fontWeight: FontWeight.w700,
                              color: kProductSuccess,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: context.hp(0.3)),

                  // name
                  SizedBox(
                    height: _nameH(context, compact),
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _nameFs(context, compact),
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(0.6)),

                  // rating (+ express)
                  SizedBox(
                    height: _ratingRowH(context, compact),
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (rating > 0) ...[
                            _stars(context, rating, compact: compact),
                            SizedBox(width: context.wp(1)),
                            Text(
                              rating.toStringAsFixed(
                                rating.truncateToDouble() == rating ? 0 : 1,
                              ),
                              style: TextStyle(
                                fontSize: context.sp(compact ? 10 : 11),
                                fontWeight: FontWeight.w700,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                          if (isExpressDelivery) ...[
                            SizedBox(width: context.wp(1.6)),
                            Icon(
                              Icons.bolt_rounded,
                              size: context.sp(14),
                              color: theme.primary,
                            ),
                            if (!compact)
                              Text(
                                'Express',
                                style: TextStyle(
                                  fontSize: context.sp(10.5),
                                  fontWeight: FontWeight.w700,
                                  color: theme.primary,
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: card,
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Stars
// ---------------------------------------------------------------------------
Widget _stars(BuildContext context, double rating, {required bool compact}) {
  final color = context.appTheme.warning;

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: List.generate(5, (i) {
      final IconData icon;
      if (rating >= i + 1) {
        icon = Icons.star_rounded;
      } else if (rating >= i + 0.5) {
        icon = Icons.star_half_rounded;
      } else {
        icon = Icons.star_outline_rounded;
      }
      return Icon(icon, size: context.sp(compact ? 10.5 : 12), color: color);
    }),
  );
}

// ---------------------------------------------------------------------------
// ADD / quantity control
//
// Shows its own spinner the moment the user taps (until the count changes,
// the parent's isLoading goes true -> false, or a 6s safety timeout), so the
// loader works even if the parent never sets isLoading.
// ---------------------------------------------------------------------------
class _AddControl extends StatefulWidget {
  final bool compact;
  final bool isLoading;
  final int itemCount;
  final int stockQuantity;
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const _AddControl({
    required this.compact,
    required this.isLoading,
    required this.itemCount,
    required this.stockQuantity,
    required this.onTap,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  State<_AddControl> createState() => _AddControlState();
}

class _AddControlState extends State<_AddControl> {
  bool _pending = false;
  Timer? _timeout;

  bool get _busy => widget.isLoading || _pending;

  void _run(VoidCallback? action) {
    if (action == null || _busy) return;

    setState(() => _pending = true);

    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 6), () {
      if (mounted && _pending) setState(() => _pending = false);
    });

    action();
  }

  @override
  void didUpdateWidget(covariant _AddControl oldWidget) {
    super.didUpdateWidget(oldWidget);

    final countChanged = oldWidget.itemCount != widget.itemCount;
    final loadingFinished = oldWidget.isLoading && !widget.isLoading;

    if (countChanged || loadingFinished) {
      _timeout?.cancel();
      _pending = false;
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = context.appTheme.primary;
    final bool compact = widget.compact;
    final double height = context.wp(compact ? 7.4 : 8.4);
    final bool busy = _busy;

    // ---- ADD ------------------------------------------------------------
    if (widget.itemCount <= 0) {
      return PressableScale(
        onTap: busy ? null : () => _run(widget.onTap),
        child: Container(
          width: context.wp(compact ? 15 : 18),
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(10)),
            border: Border.all(color: primary, width: 1.2),
            boxShadow: compact
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: busy
              ? SizedBox(
                  width: context.sp(14),
                  height: context.sp(14),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                )
              : Text(
                  'ADD',
                  style: TextStyle(
                    fontSize: context.sp(compact ? 11.5 : 12.5),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: primary,
                  ),
                ),
        ),
      );
    }

    // ---- Stepper --------------------------------------------------------
    final bool canIncrement = !busy && widget.itemCount < widget.stockQuantity;

    return Container(
      width: context.wp(compact ? 20 : 23),
      height: height,
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(context.radius(10)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _stepButton(
            context,
            icon: Icons.remove_rounded,
            height: height,
            enabled: !busy,
            onTap: () => _run(widget.onDecrement),
          ),
          Expanded(
            child: Center(
              child: busy
                  ? SizedBox(
                      width: context.sp(13),
                      height: context.sp(13),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      '${widget.itemCount}',
                      style: TextStyle(
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          _stepButton(
            context,
            icon: Icons.add_rounded,
            height: height,
            enabled: canIncrement,
            onTap: () => _run(widget.onIncrement),
          ),
        ],
      ),
    );
  }

  Widget _stepButton(
    BuildContext context, {
    required IconData icon,
    required double height,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: context.wp(widget.compact ? 6 : 6.8),
        height: height,
        child: Icon(
          icon,
          size: context.sp(16),
          color: Colors.white.withValues(alpha: enabled ? 1 : 0.45),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small badges
// ---------------------------------------------------------------------------
Widget _iconBadge(
  BuildContext context, {
  required IconData icon,
  required Color color,
}) {
  return Container(
    width: context.wp(5.4),
    height: context.wp(5.4),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Icon(icon, size: context.sp(12.5), color: color),
  );
}

Widget _bulkBadge(
  BuildContext context, {
  required bool isUnlocked,
  required bool compact,
}) {
  final Color bg = isUnlocked
      ? kProductSuccess
      : context.appTheme.black.withValues(alpha: 0.78);
  final IconData icon = isUnlocked
      ? Icons.check_circle_rounded
      : Icons.local_offer_rounded;

  // Compact: icon-only circle so it never collides with the discount ribbon
  if (compact) {
    return Container(
      width: context.wp(5.4),
      height: context.wp(5.4),
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: context.sp(11), color: Colors.white),
    );
  }

  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: context.wp(1.8),
      vertical: context.hp(0.4),
    ),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(context.radius(30)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: context.sp(11), color: Colors.white),
        SizedBox(width: context.wp(0.8)),
        Text(
          'Bulk',
          style: TextStyle(
            fontSize: context.sp(9.5),
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}