import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_event.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_state.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_document_tile.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_header_card.dart';
import 'package:housizy/features/profile/presentation/widgets/gst/gst_info_tile.dart';

class GstBillingScreen extends StatelessWidget {
  const GstBillingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          GstBloc(sl<GstRepository>())..add(const GstInitialLoaded()),

      child: const _GstBillingView(),
    );
  }
}

class _GstBillingView extends StatelessWidget {
  const _GstBillingView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: BlocBuilder<GstBloc, GstState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(child: CircularProgressIndicator());
          }
          final profile = state.gstProfile;

          if (profile == null || profile.gstin.isEmpty) {
            return Scaffold(
              backgroundColor: context.appTheme.background,
              appBar: AppAppBar(title: 'GST & Billing'),
              body: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.wp(6)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(24)),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.primary.withValues(
                            alpha: 0.08,
                          ),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: context.wp(18),
                          height: context.wp(18),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.appTheme.primary.withValues(
                              alpha: 0.1,
                            ),
                          ),
                          child: Icon(
                            Icons.receipt_long_outlined,
                            size: context.sp(32),
                            color: context.appTheme.primary,
                          ),
                        ),

                        SizedBox(height: context.hp(2)),

                        Text(
                          'No GST Details Found',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: context.sp(19),
                            fontWeight: FontWeight.w800,
                            color: context.appTheme.textPrimary,
                          ),
                        ),

                        SizedBox(height: context.hp(1)),

                        Text(
                          'Add your GST and billing details to manage your business information and invoices.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: context.sp(15),
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                            color: context.appTheme.textSecondary,
                          ),
                        ),

                        SizedBox(height: context.hp(2.5)),

                        SizedBox(
                          width: double.infinity,
                          height: context.hp(6),
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final result = await context.push(
                                AppRoutes.addGSTDetails,
                              );

                              if (result == true && context.mounted) {
                                context.read<GstBloc>().add(
                                  const GstInitialLoaded(),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.appTheme.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  context.radius(15),
                                ),
                              ),
                            ),
                            icon: Icon(
                              Icons.add,
                              color: context.appTheme.white,
                            ),
                            label: Text(
                              'Add GST Details',
                              style: TextStyle(
                                fontSize: context.sp(15),
                                fontWeight: FontWeight.w700,
                                color: context.appTheme.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          ;

          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: AppAppBar(title: 'GST & Billing'),

            // bottomNavigationBar: profile.isVerified
            //     ? Padding(
            //         padding: EdgeInsets.symmetric(
            //           horizontal: context.wp(4),
            //           vertical: context.hp(1),
            //         ),
            //         child: SizedBox(
            //           height: context.hp(7),

            //           child: ElevatedButton(
            //             style: ElevatedButton.styleFrom(
            //               backgroundColor: context.appTheme.primary,
            //               shape: RoundedRectangleBorder(
            //                 borderRadius: BorderRadius.circular(
            //                   context.radius(40),
            //                 ),
            //               ),
            //             ),

            //             onPressed: () {},

            //             child: Text(
            //               'Update GST details',
            //               style: TextStyle(
            //                 fontSize: context.sp(16),
            //                 fontWeight: FontWeight.w700,
            //                 color: context.appTheme.white,
            //               ),
            //             ),
            //           ),
            //         ),
            //       )
            //     : SizedBox(),
            body: SingleChildScrollView(
              padding: EdgeInsets.all(context.wp(4)),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  gstHeaderCard(context, profile),

                  SizedBox(height: context.hp(3)),

                  Text(
                    'ENTITY DETAILS',
                    style: TextStyle(
                      fontSize: context.sp(15),
                      fontWeight: FontWeight.bold,
                      color: context.appTheme.black,
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  Container(
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(28)),
                      boxShadow: [
                        BoxShadow(
                          offset: Offset(0, 2),
                          color: context.appTheme.shadow,
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        gstInfoTile(
                          context,
                          title: 'Legal name',
                          value: profile.legalName,
                        ),

                        gstInfoTile(
                          context,
                          title: 'GSTIN',
                          value: profile.gstin,
                        ),

                        gstInfoTile(context, title: 'PAN', value: profile.pan),

                        gstInfoTile(
                          context,
                          title: 'State',
                          value: profile.billingState,
                        ),

                        gstInfoTile(
                          context,
                          title: 'Billing\naddress',
                          value: profile.billingAddress,
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  Text(
                    'DOCUMENTS',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.bold,
                      color: context.appTheme.black,
                      letterSpacing: 1.2,
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(28)),
                      boxShadow: [
                        BoxShadow(
                          offset: Offset(0, 2),
                          color: context.appTheme.shadow,
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        gstDocumentTile(
                          context,
                          profile.gstCertificateUrl,
                          'GST Certificate',
                        ),

                        gstDocumentTile(
                          context,
                          profile.panCardUrl,
                          'PAN Card',
                        ),

                        gstDocumentTile(
                          context,
                          profile.tradeLicenseUrl,
                          'Trade License',
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: context.hp(4)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
