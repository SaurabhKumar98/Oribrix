// import 'package:flutter/material.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/utils/app_cached_image.dart';

// Widget discoverBannerCard(
//   BuildContext context, {
//   required String title,
//   required String image,
// }) {
//   return SizedBox(
//     height: context.hp(18),
//     width: double.infinity,
//     child: ClipRRect(
//       borderRadius: BorderRadius.circular(context.radius(28)),
//       child: Stack(
//         fit: StackFit.expand,
//         children: [
//           AppCachedImage(imageUrl: image, fit: BoxFit.cover),
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.bottomCenter,
//                 end: Alignment.topCenter,
//                 colors: [
//                   context.appTheme.black.withValues(alpha: 0.55),
//                   context.appTheme.black.withValues(alpha: 0.08),
//                 ],
//               ),
//             ),
//           ),

//           Padding(
//             padding: EdgeInsets.all(context.wp(5)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: context.sp(22),
//                     fontWeight: FontWeight.w800,
//                     color: context.appTheme.white,
//                   ),
//                 ),

//                 SizedBox(height: context.hp(0.5)),

//                 Text(
//                   'Verified suppliers · GST invoice · Site delivery',
//                   style: TextStyle(
//                     fontSize: context.sp(13),
//                     fontWeight: FontWeight.w600,
//                     color: context.appTheme.white.withValues(alpha: 0.92),
//                   ),
//                 ),

//                 SizedBox(height: context.hp(1.2)),

//                 Row(
//                   children: [
//                     _tagChip(context, Icons.verified_outlined, 'ISI'),
//                     SizedBox(width: context.wp(2.5)),
//                     _tagChip(context, Icons.local_shipping_outlined, '60 min'),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// Widget _tagChip(BuildContext context, IconData icon, String text) {
//   return Container(
//     padding: EdgeInsets.symmetric(
//       horizontal: context.wp(3),
//       vertical: context.hp(0.7),
//     ),

//     decoration: BoxDecoration(
//       color: context.appTheme.white.withValues(alpha: 0.92),

//       borderRadius: BorderRadius.circular(context.radius(30)),
//     ),

//     child: Row(
//       children: [
//         Icon(icon, size: context.sp(14), color: context.appTheme.black),

//         SizedBox(width: context.wp(1.2)),

//         Text(
//           text,

//           style: TextStyle(
//             fontSize: context.sp(12),
//             fontWeight: FontWeight.w700,
//             color: context.appTheme.black,
//           ),
//         ),
//       ],
//     ),
//   );
// }
