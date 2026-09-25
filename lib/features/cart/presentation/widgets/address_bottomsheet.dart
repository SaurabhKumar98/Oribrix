import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

Future<void> showAddressBottomSheet(
  BuildContext context, {
  required List<CartAddressModel> addresses,
  required Function(CartAddressModel) onSelect,
  required VoidCallback onAddAddress,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(10)),
      ),
    ),
    builder: (_) {
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Padding(
            padding: EdgeInsets.all(context.radius(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Delivery Address',
                  style: TextStyle(
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: context.hp(2)),
                InkWell(
                  onTap: () {
                    context.pop();
                    onAddAddress();
                  },
                  borderRadius: BorderRadius.circular(context.radius(15)),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(3),
                      vertical: context.hp(0.5),
                    ),
                    decoration: BoxDecoration(
                      // color: context.appTheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(context.radius(15)),
                      border: Border.all(color: context.appTheme.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: context.wp(13),
                          width: context.wp(13),

                          child: Icon(
                            Icons.add,
                            color: context.appTheme.darkGreen,
                            size: context.sp(20),
                          ),
                        ),
                        SizedBox(width: context.wp(1)),
                        Expanded(
                          child: Text(
                            'Add Address',
                            style: TextStyle(
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.w700,
                              color: context.appTheme.darkGreen,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.appTheme.primary,
                          size: context.sp(22),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: context.hp(2)),

                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];

                      return _addressCard(
                        context,
                        address: address,
                        onTap: () {
                          onSelect(address);
                          context.pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget _addressCard(
  BuildContext context, {
  required CartAddressModel address,
  required VoidCallback onTap,
}) {
  final type = (address.addressType).toLowerCase();

  final IconData icon;
  final String typeLabel;

  switch (type) {
    case 'home':
      icon = Icons.home_outlined;
      typeLabel = 'Home';
      break;

    case 'work':
    case 'office':
      icon = Icons.work_outline;
      typeLabel = 'Work';
      break;

    case 'others':
      icon = Icons.location_on;
      typeLabel = 'Shop';
      break;

    default:
      icon = Icons.location_on_outlined;
      typeLabel = address.addressType;
  }

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(context.radius(15)),
    child: Container(
      margin: EdgeInsets.only(bottom: context.radius(10)),
      padding: EdgeInsets.all(context.radius(12)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(15)),
        border: Border.all(
          color: address.isSelect
              ? context.appTheme.primary
              : context.appTheme.border,
          width: address.isSelect ? 1.2 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: context.wp(10),
            width: context.wp(10),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.appTheme.primary.withValues(alpha: 0.1),
            ),
            child: Icon(
              icon,
              color: context.appTheme.primary,
              size: context.sp(20),
            ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        address.siteName ?? address.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.appTheme.textPrimary,
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(0.5)),

                Text(
                  typeLabel,
                  style: TextStyle(
                    color: context.appTheme.textSecondary,
                    fontSize: context.sp(10),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: context.hp(0.3)),

                Text(
                  '${address.address}, ${address.city}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.appTheme.textSecondary,
                    fontSize: context.sp(11),
                  ),
                ),

                SizedBox(height: context.hp(0.2)),
                Text(
                  'Pincode: ${address.pinCode}',
                  style: TextStyle(
                    color: context.appTheme.textSecondary,
                    fontSize: context.sp(10),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: context.wp(1)),

          Icon(
            Icons.chevron_right_rounded,
            color: context.appTheme.textSecondary,
            size: context.sp(21),
          ),
        ],
      ),
    ),
  );
}
