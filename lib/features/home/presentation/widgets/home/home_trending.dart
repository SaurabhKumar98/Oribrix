// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/utils/app_cached_image.dart';
// import 'package:housizy/features/home/domain/models/home/home_response_model.dart';

// Widget trending(BuildContext context, TrendingProduct? trending) {
//   final imageUrl = trending?.image ?? '';
//   final name = trending?.name ?? 'Trending Product';

//   return Container(
//     width: double.infinity,
//     height: context.hp(21),
//     clipBehavior: Clip.antiAlias,
//     decoration: BoxDecoration(
//       color: context.appTheme.white,
//       borderRadius: BorderRadius.circular(context.radius(16)),
//     ),
//     child: Stack(
//       fit: StackFit.expand,
//       children: [
//         AppCachedImage(
//           imageUrl: imageUrl,
//           width: double.infinity,
//           height: double.infinity,
//           fit: BoxFit.cover,
//         ),

//         DecoratedBox(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Colors.black.withValues(alpha: 0.08),
//                 Colors.transparent,
//                 Colors.black.withValues(alpha: 0.20),
//               ],
//               stops: const [0.0, 0.55, 1.0],
//             ),
//           ),
//         ),

//         Positioned(
//           top: context.hp(1.3),
//           right: context.wp(3),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(context.radius(12)),
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
//               child: Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: context.wp(3),
//                   vertical: context.hp(1),
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withValues(alpha: 0.42),
//                   borderRadius: BorderRadius.circular(context.radius(12)),
//                   border: Border.all(
//                     color: Colors.white.withValues(alpha: 0.16),
//                     width: 0.8,
//                   ),
//                 ),
//                 child: Text(
//                   name,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   textAlign: TextAlign.start,
//                   style: TextStyle(
//                     fontSize: context.sp(15),
//                     fontWeight: FontWeight.w800,
//                     height: 1.15,
//                     color: context.appTheme.white,
//                     shadows: [
//                       Shadow(
//                         blurRadius: 6,
//                         offset: const Offset(0, 1),
//                         color: Colors.black.withValues(alpha: 0.8),
//                       ),
//                       Shadow(
//                         blurRadius: 12,
//                         offset: const Offset(0, 2),
//                         color: Colors.black.withValues(alpha: 0.6),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),

//         // Shop Now button
//         Positioned(
//           left: context.wp(3.5),
//           bottom: context.hp(1),
//           child: Material(
//             color: Colors.transparent,
//             child: Ink(
//               padding: EdgeInsets.symmetric(
//                 horizontal: context.wp(3),
//                 vertical: context.hp(0.5),
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.white.withValues(alpha: 0.90),
//                 borderRadius: BorderRadius.circular(context.radius(10)),
//                 border: Border.all(
//                   color: Colors.white.withValues(alpha: 0.12),
//                   width: 0.8,
//                 ),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     'Shop Now',
//                     style: TextStyle(
//                       fontSize: context.sp(10),
//                       fontWeight: FontWeight.bold,
//                       color: context.appTheme.black,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),

//         Positioned(
//           right: context.wp(3.5),
//           bottom: context.hp(1),
//           child: ClipOval(
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//               child: Container(
//                 width: context.wp(8),
//                 height: context.wp(8),
//                  decoration: BoxDecoration(
//                   color: Colors.black.withValues(alpha: 0.42),
//                   borderRadius: BorderRadius.circular(context.radius(12)),
//                   border: Border.all(
//                     color: Colors.white.withValues(alpha: 0.16),
//                     width: 0.8,
//                   ),
//                 ),
//                 child: Icon(
//                   Icons.trending_up_rounded,
//                   size: context.sp(18),
//                   color: context.appTheme.white,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }
