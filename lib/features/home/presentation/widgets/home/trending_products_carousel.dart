import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/utils/horizontal_pagination_scroll.dart';
import 'package:housizy/features/home/domain/models/home/home_response_model.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';

class _TrendingPalette {
  final Color background;
  final Color backgroundDark;
  final Color text;

  const _TrendingPalette({
    required this.background,
    required this.backgroundDark,
    required this.text,
  });
}

Color? _parseHex(String? value) {
  if (value == null) {
    return null;
  }

  var hex = value.trim().replaceAll('#', '');

  if (hex.length == 6) {
    hex = 'FF$hex';
  }

  if (hex.length != 8) {
    return null;
  }

  final parsed = int.tryParse(hex, radix: 16);

  return parsed == null ? null : Color(parsed);
}

Color _onColor(Color background) {
  return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? Colors.white
      : const Color(0xFF0F172A);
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

  _TrendingPalette _paletteFor(BuildContext context, TrendingProduct product) {
    final base =
        _parseHex(product.color) ??
        _parseHex(product.colors['dominant']) ??
        _parseHex(product.colors['vibrant']) ??
        context.appTheme.primary;

    final dark =
        _parseHex(product.colors['darkVibrant']) ??
        Color.lerp(base, Colors.black, 0.35)!;

    return _TrendingPalette(
      background: base,
      backgroundDark: Color.lerp(base, dark, 0.55)!,
      text: _onColor(base),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
          child: homeSectionTitlewithSubtitle(
            context,
            'Trending now',
            'What buyers are picking right now',
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SizedBox(
          width: double.infinity,
          height: context.hp(17),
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
                  width: context.wp(76),
                  child: _buildProductCard(context, products[index]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, TrendingProduct product) {
    final palette = _paletteFor(context, product);
    final bool hasDiscount = product.mrp > product.sellingPrice;
    final int discountPercent = hasDiscount
        ? (((product.mrp - product.sellingPrice) / product.mrp) * 100).round()
        : 0;

    return GestureDetector(
      onTap: () {
        onProductTap(product.productId);
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.background, palette.backgroundDark],
          ),
          borderRadius: BorderRadius.circular(context.radius(20)),
        ),
        child: Row(
          children: [
            _buildProductImage(context, product),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(1),
                  context.hp(1.4),
                  context.wp(3),
                  context.hp(1.4),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.text,
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: context.hp(0.7)),
                    Text(
                      '₹${product.sellingPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: palette.text,
                        fontSize: context.sp(20),
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    if (hasDiscount) ...[
                      SizedBox(height: context.hp(0.5)),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '₹${product.mrp.toStringAsFixed(0)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: palette.text.withValues(alpha: 0.75),
                                fontSize: context.sp(11),
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: palette.text.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: context.wp(2)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(1.8),
                              vertical: context.hp(0.2),
                            ),
                            decoration: BoxDecoration(
                              color: palette.text.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(
                                context.radius(20),
                              ),
                            ),
                            child: Text(
                              '$discountPercent% OFF',
                              style: TextStyle(
                                color: palette.text,
                                fontSize: context.sp(9.5),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildProductImage(BuildContext context, TrendingProduct product) {
  final double size = context.hp(12);

  return Padding(
    padding: EdgeInsets.symmetric(horizontal: context.wp(2.5)),
    child: SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.radius(14)),
        child: AppCachedImage(
          imageUrl: product.image,
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    ),
  );
}
}