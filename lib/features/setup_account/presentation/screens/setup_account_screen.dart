import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/features/setup_account/domain/repository/setup_account_repository.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_bloc.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_event.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_state.dart';
import 'package:housizy/features/setup_account/presentation/widgets/site_card.dart';

class SetupAccountScreen extends StatelessWidget {
  const SetupAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SetupAccountBloc(sl<SetupAccountRepository>()),
      child: const _SetupAccountView(),
    );
  }
}

class _SetupAccountView extends StatelessWidget {
  const _SetupAccountView();

  static const List<String> roles = [
    'Contractor',
    'Builder',
    'Homeowner',
    'Architect',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SetupAccountBloc, SetupAccountState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          bottomNavigationBar: SafeArea(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1),
                context.wp(5),
                context.hp(1),
              ),
              color: const Color(0xFFF8F8F8),
              child: AppButton(
                text: 'Continue',
                height: context.hp(6.5),
                borderRadius: context.radius(40),
                isLoading: state.isLoading,
                onTap: () {
                  context.go(AppRoutes.dashboard, extra: 0);
                  context.read<SetupAccountBloc>().add(
                    const SetupAccountSubmitted(),
                  );
                },
              ),
            ),
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(5),
                vertical: context.hp(2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set up your account',
                    style: TextStyle(
                      fontSize: context.sp(30),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D1D1D),
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    'Step 1 of 3 · Your profile',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7B7B7B),
                    ),
                  ),

                  SizedBox(height: context.hp(3.5)),

                  _title(context, 'I AM A'),

                  SizedBox(height: context.hp(1.5)),

                  Wrap(
                    spacing: context.wp(2.5),
                    runSpacing: context.hp(1),
                    children: roles.map((role) {
                      final isSelected = state.role == role;

                      return GestureDetector(
                        onTap: () {
                          context.read<SetupAccountBloc>().add(
                            RoleChanged(role),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(4),
                            vertical: context.hp(1),
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(
                              context.radius(30),
                            ),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFE2E2E2),
                            ),
                          ),
                          child: Text(
                            role,
                            style: TextStyle(
                              fontSize: context.sp(13),
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF4A4A4A),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  SizedBox(height: context.hp(3)),

                  _title(context, 'COMPANY NAME'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: 'ACME Constructions Pvt Ltd',
                    onChanged: (value) {
                      context.read<SetupAccountBloc>().add(
                        CompanyChanged(value),
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2.5)),

                  _title(context, 'GSTIN'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: '29ABCDE1234F1Z5',
                    onChanged: (value) {
                      context.read<SetupAccountBloc>().add(GstChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  _title(context, 'SITES'),

                  SizedBox(height: context.hp(1.5)),

                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.sites.length,
                    separatorBuilder: (_, _) => SizedBox(height: context.hp(2)),
                    itemBuilder: (context, index) {
                      return SiteCard(
                        site: state.sites[index],
                        index: index,
                        onSiteChanged: (value) {
                          context.read<SetupAccountBloc>().add(
                            SiteNameChanged(index, value),
                          );
                        },
                        onLocationChanged: (value) {
                          context.read<SetupAccountBloc>().add(
                            SiteLocationChanged(index, value),
                          );
                        },
                        onPincodeChanged: (value) {
                          context.read<SetupAccountBloc>().add(
                            SitePincodeChanged(index, value),
                          );
                        },
                        onDelete: () {
                          context.read<SetupAccountBloc>().add(
                            RemoveSitePressed(index),
                          );
                        },
                      );
                    },
                  ),

                  SizedBox(height: context.hp(2)),

                  GestureDetector(
                    onTap: () {
                      context.read<SetupAccountBloc>().add(
                        const AddSitePressed(),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: context.hp(6.5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(context.radius(22)),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: AppColors.primary,
                            size: context.sp(20),
                          ),

                          SizedBox(width: context.wp(1.5)),

                          Text(
                            'Add Site',
                            style: TextStyle(
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  _title(context, 'TEAM'),

                  SizedBox(height: context.hp(1.2)),

                  _field(
                    context,
                    hint: '3 members invited',
                    onChanged: (value) {
                      context.read<SetupAccountBloc>().add(TeamChanged(value));
                    },
                  ),

                  SizedBox(height: context.hp(12)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _title(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: context.sp(12),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: const Color(0xFFA0A0A0),
      ),
    );
  }

  Widget _field(
    BuildContext context, {
    required String hint,
    required Function(String value) onChanged,
  }) {
    return Container(
      height: context.hp(6.8),
      padding: EdgeInsets.symmetric(horizontal: context.wp(5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(22)),
        border: Border.all(color: const Color(0xFFE2E2E2)),
      ),
      child: Center(
        child: TextField(
          cursorColor: AppColors.primary,
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1D1D1D),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w500,
              color: const Color(0xFFA5A5A5),
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedErrorBorder: InputBorder.none,
            isCollapsed: true,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
