// import 'package:flutter/material.dart';
// import 'package:housizy/features/profile/domain/models/return_claim/return_claim_order_model.dart';

// Widget selectedOrderCard(ReturnClaimOrderModel order) {
//   return Container(
//     padding: const EdgeInsets.all(20),

//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(28),

//       border: Border.all(color: const Color(0xFFE7E7E7)),
//     ),

//     child: Row(
//       children: [
//         Container(
//           width: 54,
//           height: 54,

//           decoration: const BoxDecoration(
//             color: Color(0xFFE9F7FF),
//             shape: BoxShape.circle,
//           ),

//           child: const Icon(
//             Icons.inventory_2_outlined,
//             color: Color(0xFF12A8F4),
//           ),
//         ),

//         const SizedBox(width: 16),

//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,

//             children: [
//               Text(
//                 '${order.orderId} · ${order.title}',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w700,
//                   fontSize: 16,
//                 ),
//               ),

//               const SizedBox(height: 4),

//               Text(order.subtitle, style: const TextStyle(color: Colors.grey)),
//             ],
//           ),
//         ),

//         const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
//       ],
//     ),
//   );
// }
