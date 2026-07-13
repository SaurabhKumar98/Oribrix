import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/claim_type_chip.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/evidence_upload_box.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/selected_order_card.dart';

class ReturnClaimScreen extends StatelessWidget {
  const ReturnClaimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ReturnClaimBloc(sl<ReturnClaimRepository>())
            ..add(const ReturnClaimInitialLoaded()),

      child: const _ReturnClaimView(),
    );
  }
}

class _ReturnClaimView extends StatelessWidget {
  const _ReturnClaimView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReturnClaimBloc, ReturnClaimState>(
      builder: (context, state) {
        final order = state.orders.isNotEmpty ? state.orders.first : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          appBar: AppAppBar(title: "Return / issue / damage claim"),

          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                left: context.wp(4),
                right: context.wp(4),
                bottom: context.hp(1),
                top: context.hp(1),
              ),

              child: SizedBox(
                height: 58,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF12A8F4),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),

                  onPressed: () {
                    context.read<ReturnClaimBloc>().add(
                      const SubmitClaimPressed(),
                    );
                  },

                  child: const Text(
                    'Submit claim',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'ORDER',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                SizedBox(height: context.hp(1)),

                if (order != null) selectedOrderCard(order),

                const SizedBox(height: 28),

                Text(
                  'ISSUE TYPE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 14),

                Wrap(
                  spacing: 10,
                  runSpacing: 10,

                  children: ['Shortage', 'Damaged', 'Wrong item', 'Return']
                      .map(
                        (e) => claimTypeChip(
                          title: e,

                          selected: state.selectedClaimType == e,

                          onTap: () {
                            context.read<ReturnClaimBloc>().add(
                              ClaimTypeChanged(e),
                            );
                          },
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: 28),

                Text(
                  'PHOTO EVIDENCE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    evidenceUploadBox(),
                    evidenceUploadBox(),
                    evidenceUploadBox(),
                  ],
                ),

                const SizedBox(height: 28),

                Text(
                  'DESCRIBE THE ISSUE',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 14),

                TextField(
                  maxLines: 5,

                  onChanged: (value) {
                    context.read<ReturnClaimBloc>().add(
                      DescriptionChanged(value),
                    );
                  },

                  decoration: InputDecoration(
                    hintText:
                        'Describe shortage, damage, wrong item or return reason...',

                    filled: true,
                    fillColor: Colors.white,

                    contentPadding: const EdgeInsets.all(20),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),

                      borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),

                      borderSide: const BorderSide(color: Color(0xFFE7E7E7)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
