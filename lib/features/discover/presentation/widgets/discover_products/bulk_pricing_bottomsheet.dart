import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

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
        padding: EdgeInsets.fromLTRB(
          context.wp(5),
          context.hp(1.5),
          context.wp(5),
          context.hp(2),
        ),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Handle
              Center(
                child: Container(
                  width: 46,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),

              SizedBox(height: context.hp(1.5)),

              /// Name
              Text(
                product.name,
                style: TextStyle(
                  fontSize: context.sp(19),
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: context.hp(.5)),

              Row(
                children: [
                  Icon(
                    Icons.verified_rounded,
                    color: Colors.teal,
                    size: context.sp(16),
                  ),
                  SizedBox(width: context.wp(1)),
                  Text(
                    product.brandName,
                    style: TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.w600,
                      fontSize: context.sp(13),
                    ),
                  ),
                ],
              ),

              SizedBox(height: context.hp(1.8)),

              /// Product Summary Card
              Container(
                padding: EdgeInsets.all(context.wp(3)),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      height: context.wp(20),
                      width: context.wp(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(context.wp(2)),
                        child: AppCachedImage(
                          imageUrl: product.thumbnail,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    SizedBox(width: context.wp(4)),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Selling Price",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: context.sp(11),
                            ),
                          ),

                          SizedBox(height: context.hp(.3)),

                          Row(
                            children: [
                              Text(
                                "₹${product.sellingPrice}",
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: context.sp(21),
                                ),
                              ),

                              SizedBox(width: context.wp(2)),

                              Text(
                                "₹${product.mrp}",
                                style: TextStyle(
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                  fontSize: context.sp(13),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: context.hp(.3)),

                          Text(
                            product.priceType,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: context.sp(11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: context.hp(2)),

              Text(
                "Bulk Pricing",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: context.sp(17),
                ),
              ),

              SizedBox(height: context.hp(1.2)),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: product.bulkPricing.map((bulk) {
                    return Padding(
                      padding: EdgeInsets.only(right: context.wp(3)),
                      child: Container(
                        width: context.wp(38),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: Colors.green.withOpacity(.15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.05),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            /// Image
                            Container(
                              padding: EdgeInsets.all(context.wp(3)),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(22),
                                ),
                              ),
                              child: Container(
                                height: context.hp(8),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(context.wp(2)),
                                  child: AppCachedImage(
                                    imageUrl: product.thumbnail,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),

                            Padding(
                              padding: EdgeInsets.all(context.wp(3)),
                              child: Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.wp(3),
                                      vertical: context.hp(.35),
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: Text(
                                      "${bulk.minQty}+ Qty",
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w700,
                                        fontSize: context.sp(12),
                                      ),
                                    ),
                                  ),

                                  SizedBox(height: context.hp(.9)),

                                  Text(
                                    "₹${bulk.price}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: context.sp(22),
                                      color: Colors.green.shade700,
                                    ),
                                  ),

                                  SizedBox(height: context.hp(.2)),

                                  Text(
                                    "per Qty",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: context.sp(11),
                                    ),
                                  ),

                                  SizedBox(height: context.hp(.9)),

                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      vertical: context.hp(.6),
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.appTheme.primary
                                          .withOpacity(.08),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      "Save More",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.appTheme.primary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: context.sp(11),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
