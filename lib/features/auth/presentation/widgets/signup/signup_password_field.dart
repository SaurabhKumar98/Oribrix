// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
// import 'package:housizy/features/auth/presentation/bloc/signup/signup_event.dart';

// Widget signUpPasswordField(BuildContext context) {
//   final obscurePassword = ValueNotifier<bool>(true);

//   return ValueListenableBuilder<bool>(
//     valueListenable: obscurePassword,
//     builder: (context, isObscured, _) {
//       return Container(
//         height: context.hp(6.6),
//         padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
//         decoration: BoxDecoration(
//           color: context.appTheme.white,
//           borderRadius: BorderRadius.circular(context.radius(40)),
//           border: Border.all(color: context.appTheme.border),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: TextField(
//                 obscureText: isObscured,
//                 cursorColor: context.appTheme.primary,
//                 style: TextStyle(
//                   fontSize: context.sp(16),
//                   fontWeight: FontWeight.w500,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: '••••••••',
//                   hintStyle: TextStyle(
//                     fontSize: context.sp(16),
//                     fontWeight: FontWeight.w600,
//                     letterSpacing: 2,
//                     color: context.appTheme.hintText,
//                   ),
//                   border: InputBorder.none,
//                   enabledBorder: InputBorder.none,
//                   focusedBorder: InputBorder.none,
//                   disabledBorder: InputBorder.none,
//                   errorBorder: InputBorder.none,
//                   focusedErrorBorder: InputBorder.none,
//                   isCollapsed: true,
//                   contentPadding: EdgeInsets.zero,
//                 ),
//                 onChanged: (value) {
//                   context.read<SignupBloc>().add(SignupPasswordChanged(value));
//                 },
//               ),
//             ),
//             GestureDetector(
//               onTap: () {
//                 obscurePassword.value = !obscurePassword.value;
//               },
//               child: Icon(
//                 isObscured
//                     ? Icons.visibility_off_outlined
//                     : Icons.visibility_outlined,
//                 size: context.sp(21),
//                 color: context.appTheme.textSecondary,
//               ),
//             ),
//           ],
//         ),
//       );
//     },
//   );
// }
