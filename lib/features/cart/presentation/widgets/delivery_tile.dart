import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';

String _title(CartAddressModel address) {
  // Only show site name when address is actually linked to a site.
  final hasSite = address.siteId != null && address.siteId!.trim().isNotEmpty;
  if (hasSite && address.siteName?.trim().isNotEmpty == true) {
    return address.siteName!.trim();
  }

  final type = address.addressType.trim();
  if (type.toLowerCase() == 'live') return 'Live location';
  if (type.isNotEmpty) return type;
  return 'Delivery Address';
}

String _subtitle(CartAddressModel address) {
  final isLive =
      address.addressType.toLowerCase() == 'live' ||
      address.addressId == 'current_location';

  if (isLive) {
    final parts = <String>[
      if (address.address.trim().isNotEmpty) address.address.trim(),
      if (address.latitude != null && address.longitude != null)
        '${address.latitude!.toStringAsFixed(5)}, ${address.longitude!.toStringAsFixed(5)}',
    ];
    return parts.isEmpty ? 'Current GPS location' : parts.join(' • ');
  }

  final cityPin = [
    if (address.city.trim().isNotEmpty) address.city.trim(),
    if (address.pinCode > 0) address.pinCode.toString(),
  ].join(' - ');

  return [
    if (address.address.trim().isNotEmpty) address.address.trim(),
    if (cityPin.isNotEmpty) cityPin,
  ].join(', ');
}

Widget deliveryCheckoutAddress(
  BuildContext context, {
  required CartAddressModel? selectedAddress,
  // required bool currentLocation,
  required VoidCallback onChange,
}) {
  if (selectedAddress == null) {
    return InkWell(
      onTap: onChange,
      borderRadius: BorderRadius.circular(context.radius(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.hp(0.5)),
        child: Row(
          children: [
            Container(
              height: context.wp(9),
              width: context.wp(9),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appTheme.primary.withValues(alpha: 0.1),
              ),
              child: Icon(
                Icons.location_on_outlined,
                color: context.appTheme.primary,
                size: context.sp(19),
              ),
            ),
            SizedBox(width: context.wp(2.5)),
            Expanded(
              child: Text(
                'Select Delivery Location',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.textPrimary,
                ),
              ),
            ),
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

  final address = selectedAddress;

  return Padding(
    padding: EdgeInsets.symmetric(vertical: context.hp(0.5)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: context.wp(9),
          width: context.wp(9),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.appTheme.error.withValues(alpha: 0.1),
          ),
          child: Icon(
            Icons.location_on_outlined,
            color: context.appTheme.error,
            size: context.sp(19),
          ),
        ),

        SizedBox(width: context.wp(2.5)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _title(address),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.bold,
                  color: context.appTheme.textPrimary,
                ),
              ),
              SizedBox(height: context.hp(0.2)),
              Text(
                _subtitle(address),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textSecondary,
                ),
              ),
              if (address.fullName.trim().isNotEmpty ||
                  address.mobileNo.trim().isNotEmpty) ...[
                SizedBox(height: context.hp(0.25)),
                Text(
                  [
                    if (address.fullName.trim().isNotEmpty)
                      address.fullName.trim(),
                    if (address.mobileNo.trim().isNotEmpty)
                      '+91 ${address.mobileNo.trim()}',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ],
              if (!address.recipientDetailsComplete &&
                  address.addressType.toLowerCase() != 'live') ...[
                SizedBox(height: context.hp(0.3)),
                Text(
                  'Add name and phone for delivery',
                  style: TextStyle(
                    fontSize: context.sp(11),
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ],
          ),
        ),

        SizedBox(width: context.wp(2)),

        InkWell(
          onTap: onChange,
          borderRadius: BorderRadius.circular(context.radius(8)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(2),
              vertical: context.hp(0.8),
            ),
            child: Text(
              'Change',
              style: TextStyle(
                color: context.appTheme.error,
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// class DeliveryTile extends StatefulWidget {
//   final CartAddressModel address;
//   final VoidCallback onChange;

//   const DeliveryTile({
//     super.key,
//     required this.address,
//     required this.onChange,
//   });

//   @override
//   State<DeliveryTile> createState() => _DeliveryTileState();
// }

// class _DeliveryTileState extends State<DeliveryTile> {
//   bool showAddress = false;

//   @override
//   Widget build(BuildContext context) {
//     final address = widget.address;

//     return Container(
//       decoration: BoxDecoration(
//         color: context.appTheme.white,
//         borderRadius: BorderRadius.circular(context.radius(18)),
//         border: Border.all(
//           color: context.appTheme.primary.withValues(alpha: .15),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: context.hp(1.5)),
//                 Row(
//                   children: [
//                     Container(
//                       height: context.wp(8),
//                       width: context.wp(8),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(context.radius(12)),
//                         border: Border.all(color: context.appTheme.border),
//                       ),
//                       child: Icon(
//                         Icons.location_on_outlined,
//                         size: context.sp(18),
//                         color: context.appTheme.textSecondary,
//                       ),
//                     ),
//                     SizedBox(width: context.wp(3)),
//                     Expanded(
//                       child: Text(
//                         "Delivery Address",
//                         style: TextStyle(
//                           fontSize: context.sp(16),
//                           fontWeight: FontWeight.w700,
//                           color: context.appTheme.textPrimary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: context.hp(1)),

//           Divider(height: 1, color: context.appTheme.border, thickness: .8),

//           SizedBox(height: context.hp(1)),

//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     // Container(
//                     //   padding: EdgeInsets.all(context.radius(5)),
//                     //   decoration: BoxDecoration(
//                     //     color: context.appTheme.error.withValues(alpha: 0.1),
//                     //     shape: BoxShape.circle,
//                     //   ),
//                     //   child: Icon(
//                     //     Icons.location_pin,
//                     //     color: context.appTheme.error,
//                     //     size: context.sp(18),
//                     //   ),
//                     // ),
//                     SizedBox(width: context.wp(3)),

//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             address.siteName ?? '---',
//                             style: TextStyle(
//                               fontSize: context.sp(13),
//                               fontWeight: FontWeight.w600,
//                               color: context.appTheme.black,
//                             ),
//                           ),

//                           Row(
//                             children: [
//                               Text(
//                                 address.pinCode.toString(),
//                                 style: TextStyle(
//                                   fontSize: context.sp(12),
//                                   fontWeight: FontWeight.w500,
//                                   color: context.appTheme.textSecondary,
//                                 ),
//                               ),

//                               SizedBox(width: context.wp(3)),

//                               InkWell(
//                                 borderRadius: BorderRadius.circular(20),
//                                 onTap: () {
//                                   setState(() {
//                                     showAddress = !showAddress;
//                                   });
//                                 },
//                                 child: Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(
//                                       showAddress
//                                           ? Icons.visibility_off_outlined
//                                           : Icons.visibility_outlined,
//                                       size: context.sp(15),
//                                       color: context.appTheme.primary,
//                                     ),
//                                     SizedBox(width: context.wp(1)),
//                                     Text(
//                                       showAddress ? "Hide" : "View",
//                                       style: TextStyle(
//                                         color: context.appTheme.primary,
//                                         fontSize: context.sp(12),
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),

//                     SizedBox(width: context.wp(3)),

//                     InkWell(
//                       onTap: widget.onChange,
//                       borderRadius: BorderRadius.circular(30),
//                       child: Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: context.wp(4),
//                           vertical: context.hp(1),
//                         ),
//                         decoration: BoxDecoration(
//                           color: context.appTheme.error,
//                           borderRadius: BorderRadius.circular(
//                             context.radius(10),
//                           ),
//                         ),
//                         child: Text(
//                           "Change",
//                           style: TextStyle(
//                             color: context.appTheme.white,
//                             fontWeight: FontWeight.w700,
//                             fontSize: context.sp(12),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 if (showAddress) ...[
//                   SizedBox(height: context.hp(1.2)),

//                   Transform.translate(
//                     offset: Offset(-context.wp(2), 0),
//                     child: SizedBox(
//                       width: context.wp(100),
//                       child: Divider(
//                         color: context.appTheme.border,
//                         thickness: .8,
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: context.hp(1)),

//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Container(
//                       padding: EdgeInsets.symmetric(
//                         // horizontal: context.wp(2.5),
//                         // vertical: context.hp(.3),
//                       ),
//                       // decoration: BoxDecoration(
//                       //   color: context.appTheme.primary.withValues(alpha: .10),
//                       //   borderRadius: BorderRadius.circular(20),
//                       // ),
//                       child: Text(
//                         address.addressType,
//                         style: TextStyle(
//                           color: context.appTheme.primary,
//                           fontWeight: FontWeight.w700,
//                           fontSize: context.sp(11),
//                         ),
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: context.hp(0.5)),

//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       "${address.address}, ${address.landmark}",
//                       style: TextStyle(
//                         fontSize: context.sp(13),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: context.hp(.4)),

//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       "${address.city}, ${address.state} - ${address.pinCode}",
//                       style: TextStyle(
//                         fontSize: context.sp(12),
//                         color: context.appTheme.textSecondary,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),

//                   SizedBox(height: context.hp(0.5)),

//                   Row(
//                     children: [
//                       Icon(
//                         Icons.phone_outlined,
//                         color: context.appTheme.primary,
//                         size: context.sp(15),
//                       ),

//                       SizedBox(width: context.wp(1.5)),

//                       Text(
//                         address.mobileNo,
//                         style: TextStyle(
//                           fontSize: context.sp(12),
//                           color: context.appTheme.textSecondary,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//                 SizedBox(height: context.hp(1.5)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
