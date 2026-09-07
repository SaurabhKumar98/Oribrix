import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/orders/domain/models/orders/one_tap_order_model.dart';

Widget oneTapCard(BuildContext context, OneTapOrderModel item) {
  return StatefulBuilder(
    builder: (context, setState) {
      bool expanded = false;

      return StatefulBuilder(
        builder: (context, innerSetState) {
          return GestureDetector(
            onTap: () {
              innerSetState(() {
                expanded = !expanded;
              });
            },

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),

              margin: EdgeInsets.only(bottom: context.hp(0.5)),

              padding: EdgeInsets.all(context.wp(4)),

              decoration: BoxDecoration(
                color: context.appTheme.white,

                borderRadius: BorderRadius.circular(context.radius(26)),

                border: Border.all(color: context.appTheme.border),
              ),

              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: context.wp(14),
                        height: context.wp(14),

                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appTheme.primary.withValues(
                            alpha: 0.12,
                          ),
                        ),

                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: context.appTheme.primary,
                          size: context.sp(24),
                        ),
                      ),

                      SizedBox(width: context.wp(3.5)),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              item.title,

                              style: TextStyle(
                                fontSize: context.sp(18),
                                fontWeight: FontWeight.w700,
                                color: context.appTheme.black,
                              ),
                            ),

                            SizedBox(height: context.hp(0.3)),

                            Text(
                              '${item.items} · ${item.price}',

                              style: TextStyle(
                                fontSize: context.sp(14),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(5),
                          vertical: context.hp(1),
                        ),

                        decoration: BoxDecoration(
                          color: context.appTheme.primary,

                          borderRadius: BorderRadius.circular(
                            context.radius(40),
                          ),
                        ),

                        child: Text(
                          'Add',
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (expanded && item.products.isNotEmpty) ...[
                    SizedBox(height: context.hp(2)),

                    Divider(color: context.appTheme.border, height: 1),

                    SizedBox(height: context.hp(1.5)),

                    Column(
                      children: item.products.map((product) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: context.hp(0.8)),

                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: context.hp(0.2)),

                                child: Icon(
                                  Icons.check,
                                  size: context.sp(16),
                                  color: context.appTheme.primary,
                                ),
                              ),

                              SizedBox(width: context.wp(2.5)),

                              Expanded(
                                child: Text(
                                  product,

                                  style: TextStyle(
                                    fontSize: context.sp(14),
                                    fontWeight: FontWeight.w500,
                                    color: context.appTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
