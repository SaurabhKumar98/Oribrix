import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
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
    return BlocBuilder<GstBloc, GstState>(
      builder: (context, state) {
        final profile = state.profile;

        if (profile == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppAppBar(title: 'GST & Billing'),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1),
              ),
              child: SizedBox(
                height: context.hp(7),

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),

                  onPressed: () {},

                  child: Text(
                    'Update GST details',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.wp(4)),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  gstHeaderCard(context, profile),

                  SizedBox(height: context.hp(3)),

                  Text(
                    'ENTITY DETAILS',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.bold,
                      color: context.appTheme.black,
                      letterSpacing: 1.2,
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  Container(
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(28)),
                    ),

                    child: Column(
                      children: [
                        gstInfoTile(
                          context,
                          title: 'Legal name',
                          value: profile.companyName,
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
                          value: profile.state,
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
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(28)),
                    ),

                    child: Column(
                      children: state.documents.map((document) {
                        return gstDocumentTile(context, document);
                      }).toList(),
                    ),
                  ),

                  SizedBox(height: context.hp(4)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
