import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/horizontal_pagination_scroll.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

Color? _parseHex(String? value) {
  if (value == null) return null;

  var hex = value.trim().replaceAll('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;

  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? null : Color(parsed);
}

class TrendingProductsCarousel extends StatelessWidget {
  const TrendingProductsCarousel({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.onLoadMore,
    required this.isLoadingMore,
  });

  final List<TrendingProduct> products;
  final Future<void> Function(String productId) onProductTap;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;

  static const LinearGradient _overlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x26000000), Color(0x66000000), Color(0xCC000000)],
    stops: [0, 0.45, 1],
  );

  Color _baseColor(BuildContext context, TrendingProduct product) {
    return _parseHex(product.color) ??
        _parseHex(product.colors['dominant']) ??
        context.appTheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      height: context.hp(24),
      child: HorizontalPaginatedScroll(
        itemCount: products.length,
        isLoadingMore: isLoadingMore,
        onLoadMore: onLoadMore,
        itemSpacing: context.wp(3),
        itemBuilder: (context, index) {
          final isFirst = index == 0;
          final isLast = index == products.length - 1;

          return Padding(
            padding: EdgeInsets.only(
              left: isFirst ? context.wp(3.5) : 0,
              right: isLast ? context.wp(3.5) : 0,
            ),
            child: SizedBox(
              width: context.wp(products.length == 1 ? 93 : 86),
              child: RepaintBoundary(
                child: _buildCard(context, products[index]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, TrendingProduct product) {
    final bool hasDiscount =
        product.mrp > product.sellingPrice && product.sellingPrice > 0;
    final int discountPercent = hasDiscount
        ? (((product.mrp - product.sellingPrice) / product.mrp) * 100).round()
        : 0;

    final bool outOfStock = product.isOutOfStock;
    final String label = outOfStock
        ? 'OUT OF STOCK'
        : (hasDiscount ? '$discountPercent% OFF' : 'TOP PICK');
    final bool hasImage = product.image.trim().isNotEmpty;
    final Color base = _baseColor(context, product);

    return GestureDetector(
      onTap: () => onProductTap(product.productId),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Color.lerp(base, Colors.black, 0.35),
          borderRadius: BorderRadius.circular(context.radius(20)),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasImage)
              AppCachedImage(
                imageUrl: product.image,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
              ),
            const DecoratedBox(decoration: BoxDecoration(gradient: _overlay)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(4.5),
                context.hp(1.8),
                context.wp(4),
                context.hp(1.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: outOfStock
                        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
                        : EdgeInsets.zero,
                    decoration: outOfStock
                        ? BoxDecoration(
                            color: const Color(0xD1111111),
                            borderRadius: BorderRadius.circular(20),
                          )
                        : null,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(9.5),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(0.6)),
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(24),
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: context.hp(1.4)),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3.5),
                          vertical: context.hp(1),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(
                            context.radius(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Shop now',
                              style: TextStyle(
                                fontSize: context.sp(12.5),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(width: context.wp(1.5)),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: context.sp(16),
                              color: const Color(0xFF0F172A),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: context.wp(3)),
                      Text(
                        '₹${product.sellingPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: context.sp(16),
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (hasDiscount) ...[
                        SizedBox(width: context.wp(1.5)),
                        Flexible(
                          child: Text(
                            '₹${product.mrp.toStringAsFixed(2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: context.sp(11),
                              color: Colors.white.withValues(alpha: 0.7),
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.white.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                        ), 
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
