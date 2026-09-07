import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_response_model.dart';

void showBulkPricingBottomSheet(
  BuildContext context,
  DiscoverProductModel product,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(context.radius(30)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 30,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(5),
                  context.hp(1.2),
                  context.wp(4),
                  context.hp(1),
                ),
                child: Column(
                  children: [
                    Container(
                      width: context.wp(12),
                      height: context.hp(0.55),
                      decoration: BoxDecoration(
                        color: context.appTheme.border,
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),

                    SizedBox(height: context.hp(1.8)),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Title icon
                        Container(
                          width: context.wp(11),
                          height: context.wp(11),
                          decoration: BoxDecoration(
                            color: context.appTheme.primary,
                            borderRadius: BorderRadius.circular(
                              context.radius(14),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: context.appTheme.primary.withValues(
                                  alpha: 0.22,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.local_offer_rounded,
                            color: context.appTheme.white,
                            size: context.sp(19),
                          ),
                        ),

                        SizedBox(width: context.wp(3)),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bulk Pricing',
                                style: TextStyle(
                                  fontSize: context.sp(20),
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.3,
                                  color: context.appTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: context.hp(0.2)),
                              Text(
                                'Save more when you buy more',
                                style: TextStyle(
                                  fontSize: context.sp(11.5),
                                  fontWeight: FontWeight.w500,
                                  color: context.appTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Close button
                        Material(
                          color: context.appTheme.primary.withValues(
                            alpha: 0.07,
                          ),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.pop(context),
                            child: Padding(
                              padding: EdgeInsets.all(context.wp(2.4)),
                              child: Icon(
                                Icons.close_rounded,
                                size: context.sp(20),
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(
                height: 1,
                color: context.appTheme.border.withValues(alpha: 0.45),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    context.wp(5),
                    context.hp(1.8),
                    context.wp(5),
                    context.hp(3),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(context.wp(3)),
                        decoration: BoxDecoration(
                          color: context.appTheme.white,
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
                          // border: Border.all(
                          //   color: context.appTheme.border.withValues(
                          //     alpha: 0.7,
                          //   ),
                          // ),
                          boxShadow: [
                            BoxShadow(
                              color: context.appTheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Product image
                            Container(
                              width: context.wp(22),
                              height: context.wp(22),
                              decoration: BoxDecoration(
                                color: context.appTheme.primary.withValues(
                                  alpha: 0.035,
                                ),
                                borderRadius: BorderRadius.circular(
                                  context.radius(16),
                                ),
                                border: Border.all(
                                  color: context.appTheme.border.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                padding: EdgeInsets.all(context.wp(2)),
                                child: AppCachedImage(
                                  imageUrl: product.thumbnail,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),

                            SizedBox(width: context.wp(3.5)),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: context.sp(15.5),
                                      height: 1.2,
                                      fontWeight: FontWeight.w800,
                                      color: context.appTheme.textPrimary,
                                    ),
                                  ),

                                  SizedBox(height: context.hp(0.6)),

                                  Row(
                                    children: [
                                      Icon(
                                        Icons.verified_rounded,
                                        size: context.sp(15),
                                        color: context.appTheme.success,
                                      ),
                                      SizedBox(width: context.wp(1)),
                                      Expanded(
                                        child: Text(
                                          product.brandName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: context.sp(11.5),
                                            fontWeight: FontWeight.w700,
                                            color: context.appTheme.success,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: context.hp(0.9)),

                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '₹${product.sellingPrice}',
                                        style: TextStyle(
                                          fontSize: context.sp(20),
                                          fontWeight: FontWeight.w900,
                                          color: context.appTheme.primary,
                                        ),
                                      ),

                                      SizedBox(width: context.wp(2)),

                                      Padding(
                                        padding: EdgeInsets.only(
                                          bottom: context.hp(0.2),
                                        ),
                                        child: Text(
                                          '₹${product.mrp}',
                                          style: TextStyle(
                                            fontSize: context.sp(11.5),
                                            color:
                                                context.appTheme.textSecondary,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: context.hp(0.2)),

                                  Text(
                                    product.priceType,
                                    style: TextStyle(
                                      fontSize: context.sp(10),
                                      fontWeight: FontWeight.w500,
                                      color: context.appTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: context.hp(2.4)),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Available Offers',
                                  style: TextStyle(
                                    fontSize: context.sp(17),
                                    fontWeight: FontWeight.w900,
                                    color: context.appTheme.textPrimary,
                                  ),
                                ),
                                SizedBox(height: context.hp(0.25)),
                                Text(
                                  'Choose a quantity and unlock better pricing',
                                  style: TextStyle(
                                    fontSize: context.sp(12),
                                    fontWeight: FontWeight.w500,
                                    color: context.appTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(2.5),
                              vertical: context.hp(0.55),
                            ),
                            decoration: BoxDecoration(
                              color: context.appTheme.primary.withValues(
                                alpha: 0.07,
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              '${product.bulkPricing.length} Offers',
                              style: TextStyle(
                                fontSize: context.sp(10.5),
                                fontWeight: FontWeight.w800,
                                color: context.appTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(1.4)),

                      SizedBox(
                        height: context.hp(27),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: product.bulkPricing.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(width: context.wp(3)),
                          itemBuilder: (context, index) {
                            final bulk = product.bulkPricing[index];

                            return _BulkPriceCard(
                              context: context,
                              product: product,
                              bulk: bulk,
                              index: index,
                            );
                          },
                        ),
                      ),

                      SizedBox(height: context.hp(2)),

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(3.5),
                          vertical: context.hp(1.2),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.primary.withValues(
                            alpha: 0.045,
                          ),
                          borderRadius: BorderRadius.circular(
                            context.radius(15),
                          ),
                          border: Border.all(
                            color: context.appTheme.primary.withValues(
                              alpha: 0.10,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: context.wp(8),
                              height: context.wp(8),
                              decoration: BoxDecoration(
                                color: context.appTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.savings_rounded,
                                color: context.appTheme.white,
                                size: context.sp(15),
                              ),
                            ),

                            SizedBox(width: context.wp(2.5)),

                            Expanded(
                              child: Text(
                                'The more you buy, the more you save.',
                                style: TextStyle(
                                  fontSize: context.sp(11.5),
                                  fontWeight: FontWeight.w700,
                                  color: context.appTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _BulkPriceCard extends StatelessWidget {
  final BuildContext context;
  final DiscoverProductModel product;
  final dynamic bulk;
  final int index;

  const _BulkPriceCard({
    required this.context,
    required this.product,
    required this.bulk,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.wp(43),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(
          color: context.appTheme.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: context.appTheme.primary.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: context.hp(10),
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    color: context.appTheme.primary.withValues(alpha: 0.035),
                    padding: EdgeInsets.all(context.wp(3)),
                    child: AppCachedImage(
                      imageUrl: product.thumbnail,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                Positioned(
                  top: context.wp(2.5),
                  right: context.wp(2.5),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(2),
                      vertical: context.hp(0.45),
                    ),
                    decoration: BoxDecoration(
                      color: context.appTheme.primary,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.primary.withValues(
                            alpha: 0.22,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '${bulk.minQty}+',
                      style: TextStyle(
                        color: context.appTheme.white,
                        fontSize: context.sp(10),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(3.2),
                context.hp(1.2),
                context.wp(3.2),
                context.hp(1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${bulk.minQty}+ Quantity',
                    style: TextStyle(
                      fontSize: context.sp(11),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    '₹${bulk.price}',
                    style: TextStyle(
                      fontSize: context.sp(22),
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: context.appTheme.primary,
                    ),
                  ),

                  SizedBox(height: context.hp(0.25)),

                  Text(
                    'per ${product.priceType}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(10),
                      fontWeight: FontWeight.w500,
                      color: context.appTheme.textSecondary,
                    ),
                  ),

                  const Spacer(),

                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: context.hp(0.7)),
                    decoration: BoxDecoration(
                      color: context.appTheme.primary.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(context.radius(11)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.trending_down_rounded,
                          size: context.sp(14),
                          color: context.appTheme.primary,
                        ),
                        SizedBox(width: context.wp(1)),
                        Text(
                          'Better Price',
                          style: TextStyle(
                            fontSize: context.sp(10.5),
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
