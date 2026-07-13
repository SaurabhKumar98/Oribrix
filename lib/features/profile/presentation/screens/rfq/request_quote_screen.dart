import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';

class RequestQuoteScreen extends StatelessWidget {
  const RequestQuoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RfqBloc(sl<RfqRepository>()),
      child: const _RequestQuoteView(),
    );
  }
}

class _RequestQuoteView extends StatelessWidget {
  const _RequestQuoteView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RfqBloc, RfqState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),
          appBar: AppAppBar(title: "Request a Quote"),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1),
                context.wp(5),
                context.hp(1),
              ),
              child: SizedBox(
                height: context.hp(6),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),
                  onPressed: () {
                    context.read<RfqBloc>().add(const SubmitRfqPressed());
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Send RFQ',
                        style: TextStyle(
                          fontSize: context.sp(18),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(width: context.wp(2)),

                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: context.sp(20),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(5),
                vertical: context.hp(1.5),
              ),
              child: Column(
                children: [
                  _formCard(context),

                  SizedBox(height: context.hp(2.5)),

                  _vendorCard(context),

                  SizedBox(height: context.hp(10)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _formCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(context.radius(32)),
        boxShadow: [
          BoxShadow(
            offset: Offset(0, 0),
            blurRadius: 10,
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context, 'ITEM / SPECIFICATION'),

          SizedBox(height: context.hp(1)),

          _inputField(context, hint: 'e.g. M40 RMC · pump grade'),

          SizedBox(height: context.hp(2.3)),

          _title(context, 'QUANTITY'),

          SizedBox(height: context.hp(1)),

          _inputField(context, hint: '500 bags'),

          SizedBox(height: context.hp(2.3)),

          _title(context, 'NEED BY'),

          SizedBox(height: context.hp(1)),

          _inputField(context, hint: '22 Nov 2026'),

          SizedBox(height: context.hp(2.5)),

          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(2),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radius(24)),
              border: Border.all(color: const Color(0xFFE5E5E5)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  color: Colors.grey,
                  size: context.sp(24),
                ),

                SizedBox(width: context.wp(3)),

                Expanded(
                  child: Text(
                    'Attach BOQ / drawing (PDF, XLS)',
                    style: TextStyle(
                      fontSize: context.sp(15),
                      color: const Color(0xFF6E6E6E),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(4),
                    vertical: context.hp(1),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121212),
                    borderRadius: BorderRadius.circular(context.radius(30)),
                  ),
                  child: Text(
                    'Browse',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: context.hp(2.5)),

          _title(context, 'DELIVER TO'),

          SizedBox(height: context.hp(1)),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(2),
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(context.radius(20)),
            ),
            child: Row(
              children: [
                Icon(Icons.location_on_outlined, color: AppColors.primary),

                SizedBox(width: context.wp(2)),

                Expanded(
                  child: Text(
                    'Site B-12 · Whitefield · 560066',
                    style: TextStyle(
                      fontSize: context.sp(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
        color: AppColors.black,
      ),
    );
  }

  Widget _inputField(BuildContext context, {required String hint}) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: const Color(0xFFB1B1B1),
          fontSize: context.sp(17),
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: const Color(0xFFF9F9F9),
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.wp(5),
          vertical: context.hp(2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radius(22)),
          borderSide: const BorderSide(color: Color(0xFFE3E3E3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radius(22)),
          borderSide: BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _vendorCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(context.radius(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Multi-vendor quotes',
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),

          SizedBox(height: context.hp(0.7)),

          Text(
            'Routed to RFQ desk · quotes within 4 hrs',
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
