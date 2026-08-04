import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

class DeliveryTile extends StatefulWidget {
  final CartAddressModel address;
  final VoidCallback onChange;

  const DeliveryTile({
    super.key,
    required this.address,
    required this.onChange,
  });

  @override
  State<DeliveryTile> createState() => _DeliveryTileState();
}

class _DeliveryTileState extends State<DeliveryTile> {
  bool showAddress = false;

  @override
  Widget build(BuildContext context) {
    final address = widget.address;

    return Container(
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(18)),
        border: Border.all(
          color: context.appTheme.primary.withValues(alpha: .15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Delivery Address : ",
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.hp(0.25)),

          Divider(color: context.appTheme.border, thickness: .8),

          SizedBox(height: context.hp(0.25)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(context.radius(5)),
                decoration: BoxDecoration(
                  color: context.appTheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_pin,
                  color: context.appTheme.error,
                  size: context.sp(18),
                ),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.siteName?.toUpperCase() ?? '---',
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w600,
                        color: context.appTheme.black,
                      ),
                    ),

                    SizedBox(height: context.hp(.3)),

                    Row(
                      children: [
                        Text(
                          address.pinCode.toString(),
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                          ),
                        ),

                        SizedBox(width: context.wp(3)),

                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            setState(() {
                              showAddress = !showAddress;
                            });
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                showAddress
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: context.sp(15),
                                color: context.appTheme.primary,
                              ),
                              SizedBox(width: context.wp(1)),
                              Text(
                                showAddress ? "Hide" : "View",
                                style: TextStyle(
                                  color: context.appTheme.primary,
                                  fontSize: context.sp(12),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(3)),
              InkWell(
                onTap: widget.onChange,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1),
                  ),
                  decoration: BoxDecoration(
                    color: context.appTheme.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    "Change",
                    style: TextStyle(
                      color: context.appTheme.white,
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(12),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (showAddress) ...[
            SizedBox(height: context.hp(1.2)),

            Divider(color: context.appTheme.border, thickness: .8),

            SizedBox(height: context.hp(1)),

            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(2.5),
                  vertical: context.hp(.3),
                ),
                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  address.addressType,
                  style: TextStyle(
                    color: context.appTheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: context.sp(11),
                  ),
                ),
              ),
            ),

            SizedBox(height: context.hp(1)),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${address.address}, ${address.landmark}",
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            SizedBox(height: context.hp(.4)),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${address.city}, ${address.state} - ${address.pinCode}",
                style: TextStyle(
                  fontSize: context.sp(12),
                  color: context.appTheme.textSecondary,
                ),
              ),
            ),

            SizedBox(height: context.hp(1)),

            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  color: context.appTheme.primary,
                  size: context.sp(15),
                ),

                SizedBox(width: context.wp(1.5)),

                Text(
                  address.mobileNo,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
