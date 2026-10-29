import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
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

const double _outerPad = 4; 
const double _border = 1;
const double _textPad = 3; 

double _imageSize(double width) => width - 2 * (_outerPad + _border);

double _chipFs(BuildContext c) => c.sp(10.5);
double _chipH(BuildContext c) => _chipFs(c) * 1.2 + 8;

double _priceFs(BuildContext c) => c.sp(17);
double _priceH(BuildContext c) => c.sp(23);

double _discFs(BuildContext c) => c.sp(11.5);
double _discH(BuildContext c) => _discFs(c) * 1.3;

double _nameFs(BuildContext c) => c.sp(13);
double _nameH(BuildContext c) => _nameFs(c) * 1.25 * 2;

double _metaFs(BuildContext c) => c.sp(10.5);
double _metaH(BuildContext c) => _metaFs(c) * 1.3;

double discoverProductCardHeight(BuildContext context, double width) {
  return 2 * (_outerPad + _border) +
      _imageSize(width) +
      8 + // gap after image
      _chipH(context) +
      6 +
      _priceH(context) +
      1 +
      _discH(context) +
      3 +
      _nameH(context) +
      3 +
      _metaH(context) +
      4; // bottom breathing room
}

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
  final double selling =
      double.tryParse(product.sellingPrice.toString()) ?? 0.0;
  final bool hasDiscount = mrp > selling && selling > 0;
  final int discount = hasDiscount ? ((mrp - selling) / mrp * 100).round() : 0;
  final bool outOfStock = product.stockQuantity <= 0;
  final bool lowStock = !outOfStock && product.stockQuantity <= 5;

  final String description = (product.description as String?)?.trim() ?? '';
  final String brand = product.brandName.trim();

  final String tag = brand.isNotEmpty ? brand : description;

  double? minBulk;
  for (final b in product.bulkPricing) {
    final p = double.tryParse(b.price.toString());
    if (p != null && p > 0 && (minBulk == null || p < minBulk)) {
      minBulk = p;
    }
  }

  return LayoutBuilder(
    builder: (context, constraints) {
      final double width = constraints.maxWidth;
      final double imageSize = _imageSize(width);

      return Container(
        width: width,
        padding: const EdgeInsets.all(_outerPad),
        decoration: BoxDecoration(
          color: theme.white,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(
            color: AppColors.navy.withValues(alpha: 0.12),
            width: _border,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: imageSize,
              width: imageSize,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(context.radius(10)),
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
                          color: Colors.white.withValues(alpha: 0.65),
                        ),
                      ),

                    if (hasBulkPricing)
                      Positioned(
                        left: 5,
                        top: 5,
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
                          ),
                        ),
                      ),

                    if (isBestSeller)
                      Positioned(
                        right: 5,
                        top: 5,
                        child: _iconBadge(
                          context,
                          icon: Icons.local_fire_department_rounded,
                          color: theme.warning,
                        ),
                      ),

                    if (lowStock)
                      Positioned(
                        left: 5,
                        bottom: 5,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade800,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Only ${product.stockQuantity} left',
                            style: TextStyle(
                              fontSize: context.sp(8.5),
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                    if (outOfStock)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.black.withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Out of stock',
                            style: TextStyle(
                              fontSize: context.sp(9.5),
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                    if (!outOfStock)
                      Positioned(
                        right: 5,
                        bottom: 5,
                        child: _AddControl(
                          imageSize: imageSize,
                          isLoading: isQuantityLoading,
                          itemCount: currentItemCount,
                          stockQuantity: product.stockQuantity,
                          onTap: onTap,
                          onIncrement: onIncrement,
                          onDecrement: onDecrement,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _textPad),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _chipH(context),
                    width: double.infinity,
                    child: tag.isEmpty
                        ? null
                        : Row(
                            children: [
                              Flexible(
                                child: Container(
                                  height: _chipH(context),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.navy.withValues(
                                      alpha: 0.07,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: theme.navy.withValues(
                                        alpha: 0.35,
                                      ),
                                      width: 1,
                                    ),
                                  ),
                                  child: Center(
                                    widthFactor: 1,
                                    child: Text(
                                      tag,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: _chipFs(context),
                                        height: 1.2,
                                        fontWeight: FontWeight.w600,
                                        color: theme.navy,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 6),

                  SizedBox(
                    height: _priceH(context),
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: _priceRow(
                        context,
                        selling: selling,
                        mrp: mrp,
                        hasDiscount: hasDiscount,
                        minBulk: minBulk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 1),

                  SizedBox(
                    height: _discH(context),
                    width: double.infinity,
                    child: hasDiscount
                        ? Text(
                            '$discount% OFF',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: _discFs(context),
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              color: kProductSuccess,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 3),

                  // Name (2 lines)
                  SizedBox(
                    height: _nameH(context),
                    width: double.infinity,
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: _nameFs(context),
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        color: theme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),

                  // Meta line: [star rating] | [bolt EXPRESS]
                  SizedBox(
                    height: _metaH(context),
                    width: double.infinity,
                    child: Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: context.sp(13),
                          color: rating > 0
                              ? kProductSuccess
                              : theme.textSecondary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          rating > 0
                              ? rating.toStringAsFixed(
                                  rating.truncateToDouble() == rating ? 0 : 1,
                                )
                              : 'New',
                          style: TextStyle(
                            fontSize: _metaFs(context),
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: rating > 0
                                ? kProductSuccess
                                : theme.textSecondary,
                          ),
                        ),
                        if (isExpressDelivery) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 1,
                            height: _metaFs(context),
                            color: theme.border,
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.bolt_rounded,
                            size: context.sp(13),
                            color: AppColors.navy,
                          ),
                          const SizedBox(width: 1),
                          Flexible(
                            child: Text(
                              'EXPRESS',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: _metaFs(context),
                                height: 1.3,
                                letterSpacing: 0.3,
                                fontWeight: FontWeight.w600,
                                color: theme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _priceRow(
  BuildContext context, {
  required double selling,
  required double mrp,
  required bool hasDiscount,
  required double? minBulk,
}) {
  final theme = context.appTheme;

  if (selling > 0) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '₹${_price(selling)}',
          maxLines: 1,
          style: TextStyle(
            fontSize: _priceFs(context),
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 5),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '₹${_price(mrp)}',
              maxLines: 1,
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w500,
                color: theme.textSecondary,
                decoration: TextDecoration.lineThrough,
                decorationColor: theme.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  if (minBulk != null) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '₹${_price(minBulk)}',
          maxLines: 1,
          style: TextStyle(
            fontSize: _priceFs(context),
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            'bulk price',
            style: TextStyle(
              fontSize: context.sp(10),
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  return Text(
    'Price on request',
    maxLines: 1,
    style: TextStyle(
      fontSize: context.sp(12),
      fontWeight: FontWeight.w700,
      color: theme.textSecondary,
    ),
  );
}

class _AddControl extends StatefulWidget {
  final double imageSize;
  final bool isLoading;
  final int itemCount;
  final int stockQuantity;
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  const _AddControl({
    required this.imageSize,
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

  BoxDecoration _boxDecoration(BuildContext context) {
    return BoxDecoration(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(context.radius(10)),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.35),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = _busy;
    const double height = 34;

    // ---- "+" button ------------------------------------------------------
    if (widget.itemCount <= 0) {
      return PressableScale(
        onTap: busy ? null : () => _run(widget.onTap),
        child: Container(
          width: height,
          height: height,
          alignment: Alignment.center,
          decoration: _boxDecoration(context),
          child: busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.add_rounded, size: 22, color: Colors.white),
        ),
      );
    }

    // ---- Stepper: [ - 1 + ] ---------------------------------------------
    final double stepperWidth = (widget.imageSize * 0.8).clamp(78.0, 96.0);
    final bool canIncrement = !busy && widget.itemCount < widget.stockQuantity;

    return Container(
      width: stepperWidth,
      height: height,
      decoration: _boxDecoration(context),
      child: Row(
        children: [
          _stepButton(
            icon: Icons.remove_rounded,
            enabled: !busy,
            onTap: () => _run(widget.onDecrement),
          ),
          Expanded(
            child: Center(
              child: busy
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      '${widget.itemCount}',
                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          _stepButton(
            icon: Icons.add_rounded,
            enabled: canIncrement,
            onTap: () => _run(widget.onIncrement),
          ),
        ],
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 28,
        height: 34,
        child: Icon(
          icon,
          size: 20,
          color: Colors.white.withValues(alpha: enabled ? 1 : 0.4),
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
    width: 20,
    height: 20,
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
    child: Icon(icon, size: 13, color: color),
  );
}

Widget _bulkBadge(BuildContext context, {required bool isUnlocked}) {
  final Color bg = isUnlocked
      ? kProductSuccess
      : AppColors.navy.withValues(alpha: 0.9);
  final IconData icon = isUnlocked
      ? Icons.check_circle_rounded
      : Icons.local_offer_rounded;

  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: Colors.white),
        const SizedBox(width: 3),
        Text(
          'Bulk',
          style: TextStyle(
            fontSize: context.sp(8.5),
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}