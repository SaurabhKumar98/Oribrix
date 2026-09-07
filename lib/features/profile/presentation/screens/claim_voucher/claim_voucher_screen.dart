import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_image_picker.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_button.dart';
import 'package:housizy/core/widget/app_page_scaffold.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_event.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_state.dart';
import 'package:housizy/features/profile/presentation/widgets/claim_voucher/approved_voucher_card.dart';
import 'package:housizy/features/profile/presentation/widgets/claim_voucher/upload_coupon_card.dart';
import 'package:image_picker/image_picker.dart';

class ClaimVoucherScreen extends StatelessWidget {
  const ClaimVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ClaimVoucherBloc(sl<ClaimVoucherRepository>())
            ..add(const LoadApprovedVouchers()),
      child: const _ClaimVoucherView(),
    );
  }
}

class _ClaimVoucherView extends StatefulWidget {
  const _ClaimVoucherView();

  @override
  State<_ClaimVoucherView> createState() => _ClaimVoucherViewState();
}

class _ClaimVoucherViewState extends State<_ClaimVoucherView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<ClaimVoucherBloc>();
      final state = bloc.state;

      if (!state.isLoading && !state.isPaginationLoading && state.hasMore) {
        bloc.add(const onLoadMoreApprovedVouchers());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      backgroundColor: context.appTheme.background,
      appBar: const AppAppBar(title: "Claim Voucher"),
      child: BlocConsumer<ClaimVoucherBloc, ClaimVoucherState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            AppToast.success(context, state.successMessage!);

            context.read<ClaimVoucherBloc>()
              ..add(const ClearClaimVoucherMessages())
              ..add(const LoadApprovedVouchers());
          }

          if (state.errorMessage != null) {
            AppToast.error(context, state.errorMessage!);

            context.read<ClaimVoucherBloc>().add(
              const ClearClaimVoucherMessages(),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.approvedVouchers.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(context.wp(5)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UploadCouponCard(
                  image: state.selectedImage,
                  onTap: () async {
                    final source = await showPicker(context);

                    if (source == null) return;

                    final picker = ImagePicker();

                    final XFile? file = await picker.pickImage(
                      source: source,
                      imageQuality: 80,
                    );

                    if (file != null && context.mounted) {
                      context.read<ClaimVoucherBloc>().add(
                        VoucherImagePicked(File(file.path)),
                      );
                    }
                  },
                ),

                SizedBox(height: context.hp(2.5)),

                AppButton(
                  height: context.hp(6),
                  borderRadius: context.radius(15),
                  text: "Request for Claim",
                  isLoading: state.isSubmitting,
                  onTap: () {
                    if (state.selectedImage == null) {
                      AppToast.warning(
                        context,
                        "Please select a voucher image.",
                      );
                      return;
                    }

                    context.read<ClaimVoucherBloc>().add(
                      const RequestClaimSubmitted(),
                    );
                  },
                ),

                SizedBox(height: context.hp(3)),

                Text(
                  "APPROVED VOUCHERS",
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: context.appTheme.black.withValues(alpha: 0.8),
                  ),
                ),

                SizedBox(height: context.hp(1)),

                if (state.approvedVouchers.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.wp(5)),
                    decoration: BoxDecoration(
                      color: context.appTheme.white,
                      borderRadius: BorderRadius.circular(context.radius(18)),
                      boxShadow: [
                        BoxShadow(
                          color: context.appTheme.shadow,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.hourglass_empty_sharp,
                            size: context.sp(40),
                          ),
                          SizedBox(height: context.hp(1)),
                          Text(
                            "No approved vouchers",
                            style: TextStyle(
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.w500,
                              color: context.appTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    itemCount: state.approvedVouchers.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (_, __) =>
                        SizedBox(height: context.hp(1.5)),
                    itemBuilder: (_, index) {
                      return ApprovedVoucherCard(
                        voucher: state.approvedVouchers[index],
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
