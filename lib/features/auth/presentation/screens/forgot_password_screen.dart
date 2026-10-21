// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_content.dart';
// import 'package:housizy/features/auth/presentation/widgets/forgot_password/forgot_password_title.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/widget/app_backbutton.dart';
// import 'package:housizy/core/widget/app_toast.dart';
// import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
// import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_state.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});

//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: context.appTheme.background,
//       appBar: AppBar(
//         backgroundColor: context.appTheme.white,
//         surfaceTintColor: context.appTheme.white,
//         elevation: 0,
//         leading: Padding(
//           padding: EdgeInsets.symmetric(
//             horizontal: context.wp(2.5),
//             vertical: context.hp(1),
//           ),
//           child: AppBackButton(backgroundColor: context.appTheme.white),
//         ),
//       ),
//       body: SafeArea(
//         child: BlocConsumer<ForgotPasswordBloc, ForgotPasswordState>(
//           listener: (context, state) {
//             if (state.errorMessage != null) {
//               AppToast.error(context, state.errorMessage!);
//             }
//             if (state.isUpdatedPassword) {
//               if (state.successMessage != null) {
//                 AppToast.success(context, state.successMessage!);
//               }
//               context.pop();
//             }
//           },
//           builder: (context, state) {
//             return SingleChildScrollView(
//               padding: EdgeInsets.symmetric(
//                 horizontal: context.wp(6),
//                 vertical: context.hp(1),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (!state.otpVerified) ...[
//                     forgotPasswordTitle(context),
//                     SizedBox(height: context.hp(2)),
//                   ],
//                   forgotPasswordContent(context, state),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
