// import 'package:flutter/material.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';

// Widget ratingCard(
//   BuildContext context, {
//   required int rating,
//   required Function(int value) onRatingChanged,
// }) {
//   final chips = ['On-time', 'Packaging', 'Driver'];

//   return Container(
//     padding: EdgeInsets.all(context.wp(5)),
//     decoration: BoxDecoration(
//       color: context.appTheme.white,
//       borderRadius: BorderRadius.circular(context.radius(28)),
//       border: Border.all(color: context.appTheme.border),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Rate this delivery',
//           style: TextStyle(
//             fontSize: context.sp(18),
//             fontWeight: FontWeight.w700,
//           ),
//         ),

//         SizedBox(height: context.hp(0.5)),

//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: List.generate(
//             5,
//             (index) => GestureDetector(
//               onTap: () => onRatingChanged(index + 1),
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
//                 child: Icon(
//                   index < rating
//                       ? Icons.star_rounded
//                       : Icons.star_border_rounded,
//                   size: context.sp(38),
//                   color: index < rating ? Colors.amber : Colors.grey.shade400,
//                 ),
//               ),
//             ),
//           ),
//         ),

//         SizedBox(height: context.hp(1)),

//         Wrap(
//           spacing: 8,
//           runSpacing: 8,
//           children: chips.map((chip) {
//             return Container(
//               padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 borderRadius: BorderRadius.circular(30),
//                 border: Border.all(color: Colors.grey.shade200),
//                 boxShadow: [
//                   BoxShadow(
//                     offset: Offset(0, 4),
//                     blurRadius: 5,
//                     color: context.appTheme.primary.withValues(alpha: 0.3),
//                   ),
//                 ],
//               ),
//               child: Text(
//                 chip,
//                 style: TextStyle(
//                   fontSize: context.sp(16),
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             );
//           }).toList(),
//         ),

//         SizedBox(height: context.hp(1.5)),

//         SizedBox(
//           width: double.infinity,
//           height: context.hp(6),
//           child: ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: context.appTheme.primary,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(context.radius(40)),
//               ),
//             ),
//             onPressed: () {},
//             child: Text(
//               'Submit feedback',
//               style: TextStyle(
//                 fontSize: context.sp(16),
//                 fontWeight: FontWeight.w700,
//                 color: context.appTheme.white,
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }
