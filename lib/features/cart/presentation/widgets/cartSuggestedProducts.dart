import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/siggest_cart_models.dart';

class CartSuggestedProducts extends StatelessWidget {
  final List<SuggestedProductModel> products;
  final String? addingProductId;
  final ValueChanged<SuggestedProductModel> onTap;
  final ValueChanged<SuggestedProductModel> onAdd;

  const CartSuggestedProducts({
    super.key,
    required this.products,
    required this.onTap,
    required this.onAdd,
    this.addingProductId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    if (products.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3.5)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You might also like',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(1.6)),
          LayoutBuilder(
            builder: (context, constraints) {
              final gap = context.wp(2.5);
              final itemWidth = (constraints.maxWidth - gap * 2) / 3;

              return Wrap(
                spacing: gap,
                runSpacing: context.hp(2),
                children: products
                    .map(
                      (p) => SizedBox(
                        width: itemWidth,
                        child: _SuggestedCard(
                          product: p,
                          isAdding: addingProductId == p.productId,
                          onTap: () => onTap(p),
                          onAdd: () => onAdd(p),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SuggestedCard extends StatelessWidget {
  final SuggestedProductModel product;
  final bool isAdding;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _SuggestedCard({
    required this.product,
    required this.isAdding,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final hasDiscount =
        product.discountPercentage > 0 && product.mrp > product.sellingPrice;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radius(14)),
              border: Border.all(color: theme.border, width: 0.8),
            ),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(context.radius(13)),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        product.thumbnail.isEmpty
                            ? _placeholder(context)
                            : Image.network(
                                product.thumbnail,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _placeholder(context),
                              ),
                        if (!product.canAdd)
                          Container(
                            color: Colors.white.withValues(alpha: 0.7),
                            alignment: Alignment.center,
                            child: Text(
                              'Out of stock',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: context.sp(10.5),
                                fontWeight: FontWeight.w700,
                                color: theme.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(1.5),
                    vertical: context.hp(0.6),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${product.minOrderQuantity} ${product.unit}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(10.5),
                            fontWeight: FontWeight.w700,
                            color: theme.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: context.wp(1)),
                      _addButton(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.hp(0.8)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${product.sellingPrice.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
              if (product.mrp > product.sellingPrice) ...[
                SizedBox(width: context.wp(1.2)),
                Flexible(
                  child: Text(
                    '₹${product.mrp.toStringAsFixed(0)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(10.5),
                      color: theme.textSecondary,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (hasDiscount) ...[
            SizedBox(height: context.hp(0.3)),
            Text(
              '${product.discountPercentage}% OFF on MRP',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10.5),
                fontWeight: FontWeight.w700,
                color: theme.success,
              ),
            ),
          ],
          SizedBox(height: context.hp(0.4)),
          Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(12),
              fontWeight: FontWeight.w600,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.5)),
          if (product.brandName.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(1.8),
                vertical: context.hp(0.25),
              ),
              decoration: BoxDecoration(
                color: theme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(context.radius(6)),
              ),
              child: Text(
                product.brandName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(10),
                  fontWeight: FontWeight.w600,
                  color: theme.primary,
                ),
              ),
            ),
          SizedBox(height: context.hp(0.5)),
          _ratingRow(context),
        ],
      ),
    );
  }

  Widget _addButton(BuildContext context) {
    final theme = context.appTheme;
    final enabled = product.canAdd && !isAdding;

    return GestureDetector(
      onTap: enabled ? onAdd : null,
      child: Container(
        constraints: BoxConstraints(minWidth: context.wp(10)),
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2),
          vertical: context.hp(0.7),
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.primary.withValues(alpha: enabled ? 0.08 : 0.03),
          borderRadius: BorderRadius.circular(context.radius(8)),
          border: Border.all(
            color: theme.primary.withValues(alpha: enabled ? 1 : 0.3),
            width: 1.2,
          ),
        ),
        child: isAdding
            ? SizedBox(
                width: context.sp(12),
                height: context.sp(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.primary,
                ),
              )
            : Text(
                'ADD',
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w800,
                  color: theme.primary.withValues(alpha: enabled ? 1 : 0.4),
                ),
              ),
      ),
    );
  }

  Widget _ratingRow(BuildContext context) {
    final value = double.tryParse(product.rating) ?? 0;
    if (value <= 0) return const SizedBox.shrink();

    final theme = context.appTheme;

    return Row(
      children: [
        ...List.generate(5, (i) {
          IconData icon;
          if (value >= i + 1) {
            icon = Icons.star_rounded;
          } else if (value >= i + 0.5) {
            icon = Icons.star_half_rounded;
          } else {
            icon = Icons.star_outline_rounded;
          }
          return Icon(icon, size: context.sp(11), color: Colors.amber);
        }),
        if (product.totalReviews > 0) ...[
          SizedBox(width: context.wp(1)),
          Flexible(
            child: Text(
              '${product.totalReviews}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: context.sp(10),
                color: theme.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: context.appTheme.primary.withValues(alpha: 0.06),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: context.sp(26),
        color: context.appTheme.primary.withValues(alpha: 0.5),
      ),
    );
  }
}