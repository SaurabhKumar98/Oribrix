import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/logout/logout_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_event.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_state.dart';

Future<void> showLogoutBottomsheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,

    builder: (_) {
      return BlocProvider(
        create: (_) => LogoutBloc(sl<LogoutRepository>()),

        child: const _LogoutBottomsheetView(),
      );
    },
  );
}

class _LogoutBottomsheetView extends StatelessWidget {
  const _LogoutBottomsheetView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LogoutBloc, LogoutState>(
      listener: (context, state) {
        if (state.successMessage.isNotEmpty) {
          AppToast.success(context, state.successMessage);
          sl<CartSummaryCubit>().reset();
          context.go(AppRoutes.login);
        }
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },

      builder: (context, state) {
        return Container(
          padding: EdgeInsets.all(context.wp(5)),

          decoration: BoxDecoration(
            color: context.appTheme.white,

            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),

          child: SafeArea(
            top: false,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Container(
                  width: 50,
                  height: 5,

                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                SizedBox(height: context.hp(3)),

                Container(
                  width: context.wp(18),
                  height: context.wp(18),

                  decoration: BoxDecoration(
                    color: context.appTheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),

                  child: Icon(
                    Icons.logout_rounded,
                    color: context.appTheme.primary,
                    size: 32,
                  ),
                ),

                SizedBox(height: context.hp(2.5)),

                Text(
                  'Logout?',
                  style: TextStyle(
                    fontSize: context.sp(24),
                    fontWeight: FontWeight.w800,
                  ),
                ),

                SizedBox(height: context.hp(1)),

                Text(
                  'Are you sure you want to logout from your account?',
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: context.sp(14),
                    color: context.appTheme.textSecondary,
                    height: 1.5,
                  ),
                ),

                SizedBox(height: context.hp(4)),

                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: context.hp(6.5),

                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),

                            side: BorderSide(color: Colors.grey.shade300),
                          ),

                          onPressed: () {
                            context.pop();
                          },

                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: context.sp(16),
                              fontWeight: FontWeight.w700,
                              color: context.appTheme.black,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: context.wp(4)),

                    Expanded(
                      child: SizedBox(
                        height: context.hp(6.5),

                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: context.appTheme.navy,

                            elevation: 0,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                          ),

                          onPressed: state.loading
                              ? null
                              : () {
                                  context.read<LogoutBloc>().add(
                                    const LogoutPressed(),
                                  );
                                },

                          child: state.loading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,

                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: context.appTheme.white,
                                  ),
                                )
                              : Text(
                                  'Logout',
                                  style: TextStyle(
                                    fontSize: context.sp(16),
                                    fontWeight: FontWeight.w700,
                                    color: context.appTheme.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: context.hp(1)),
              ],
            ),
          ),
        );
      },
    );
  }
}
