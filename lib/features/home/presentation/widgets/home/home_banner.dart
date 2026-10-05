// import 'package:flutter/material.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

// Widget homeBanner(BuildContext context, HomeBanner? banner) {
//   return Container(
//     width: double.infinity,
//     padding: EdgeInsets.symmetric(
//       horizontal: context.wp(4),
//       vertical: context.hp(2),
//     ),
//     decoration: BoxDecoration(
//       borderRadius: BorderRadius.circular(context.radius(28)),
//       gradient: const LinearGradient(
//         colors: [Color(0xFF7CC5F0), Color(0xFF469CD7)],
//       ),
//     ),
//     child: Row(
//       children: [
//         Container(
//           width: context.wp(12),
//           height: context.wp(12),
//           decoration: BoxDecoration(
//             color: context.appTheme.primary,
//             shape: BoxShape.circle,
//           ),
//           child: Icon(
//             Icons.local_offer_outlined,
//             color: context.appTheme.white,
//             size: context.sp(26),
//           ),
//         ),

//         SizedBox(width: context.wp(2)),

//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 banner?.title ?? 'Bulk Saver · 18% off',
//                 style: TextStyle(
//                   fontSize: context.sp(15),
//                   fontWeight: FontWeight.bold,
//                   color: context.appTheme.white,
//                 ),
//               ),

//               SizedBox(height: context.hp(0.3)),

//               Text(
//                 banner?.description ?? 'Request a quote for BOQ > ₹1L',
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: TextStyle(
//                   fontSize: context.sp(11),
//                   fontWeight: FontWeight.w500,
//                   color: context.appTheme.white.withValues(alpha: 0.7),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }
