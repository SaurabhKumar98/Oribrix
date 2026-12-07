import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/show_source_bootmsheet.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';

class ReturnClaimScreen extends StatelessWidget {
  final String orderId;
  final String itemId;
  final String vendorProductId;
  final String productId;
  final String productName;
  final String productImage;
  final int quantity;
  final double itemPrice;
  final double itemTotalAmount;
  final double refundAmount;

  const ReturnClaimScreen({
    super.key,
    required this.orderId,
    required this.itemId,
    required this.vendorProductId,
    this.productId = '',
    required this.productName,
    required this.productImage,
    required this.quantity,
    this.itemPrice = 0,
    this.itemTotalAmount = 0,
    this.refundAmount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReturnClaimBloc(
        sl<ReturnClaimRepository>(),
        orderId: orderId,
        itemId: itemId,
        vendorProductId: vendorProductId,
        productId: productId,
        maxQuantity: quantity,
      ),
      child: _ReturnClaimView(
        productName: productName,
        productImage: productImage,
        quantity: quantity,
        itemPrice: itemPrice,
        itemTotalAmount: itemTotalAmount,
        refundAmount: refundAmount,
      ),
    );
  }
}

class _IssueType {
  final String label;
  final String subtitle;
  final IconData icon;

  const _IssueType(this.label, this.subtitle, this.icon);
}

class _ReturnClaimView extends StatelessWidget {
  final String productName;
  final String productImage;
  final int quantity;
  final double itemPrice;
  final double itemTotalAmount;
  final double refundAmount;

  const _ReturnClaimView({
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.itemPrice,
    required this.itemTotalAmount,
    required this.refundAmount,
  });

  // Labels must stay exactly the same, the bloc/API uses them as values.
  static const List<_IssueType> _issueTypes = [
    _IssueType(
      'Wrong Quantity',
      'Received less or more',
      Icons.format_list_numbered_rounded,
    ),
    _IssueType(
      'Damaged',
      'Broken or defective',
      Icons.broken_image_outlined,
    ),
    _IssueType(
      'Wrong item',
      'Not what I ordered',
      Icons.swap_horiz_rounded,
    ),
    _IssueType(
      'Return',
      'I want to send it back',
      Icons.assignment_return_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReturnClaimBloc, ReturnClaimState>(
      listenWhen: (previous, current) =>
          previous.isSubmitted != current.isSubmitted ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.isSubmitted) {
          AppToast.success(context, 'Return request submitted successfully');
          context.pushReplacement(AppRoutes.returnHistory);
          return;
        }

        if (state.errorMessage != null &&
            state.errorMessage!.trim().isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        final theme = context.appTheme;

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Scaffold(
            backgroundColor: theme.background,
            appBar: AppAppBar(title: 'Return / Claim'),
            bottomNavigationBar: _SubmitBar(
              isSubmitting: state.isSubmitting,
              returnQuantity: state.returnQuantity,
              claimType: state.selectedClaimType,
              onPressed: () {
                FocusScope.of(context).unfocus();
                context.read<ReturnClaimBloc>().add(const SubmitClaimPressed());
              },
            ),
            body: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(1.8),
                context.wp(4),
                context.hp(3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProductCard(
                    productName: productName,
                    productImage: productImage,
                    quantity: quantity,
                    itemPrice: itemPrice,
                    itemTotalAmount: itemTotalAmount,
                    refundAmount: refundAmount,
                  ),
                  SizedBox(height: context.hp(1.8)),

                  _SectionCard(
                    title: 'How many items?',
                    subtitle: 'Choose the quantity you want to return',
                    child: _QuantityStepper(
                      maxQuantity: quantity,
                      quantity: state.returnQuantity,
                      onChanged: (value) => context.read<ReturnClaimBloc>().add(
                        ReturnQuantityChanged(value),
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(1.8)),

                  _SectionCard(
                    title: 'What went wrong?',
                    subtitle: 'Select one reason',
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _issueTypes.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: context.wp(2.5),
                        crossAxisSpacing: context.wp(2.5),
                        mainAxisExtent: context.hp(11.5),
                      ),
                      itemBuilder: (context, index) {
                        final type = _issueTypes[index];

                        return _IssueTile(
                          type: type,
                          selected: state.selectedClaimType == type.label,
                          onTap: () => context.read<ReturnClaimBloc>().add(
                            ClaimTypeChanged(type.label),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: context.hp(1.8)),

                  _SectionCard(
                    title: 'Add photos',
                    subtitle: 'Clear photos help us approve faster',
                    trailing: '${state.selectedImages.length}/3',
                    child: _EvidenceSection(images: state.selectedImages),
                  ),
                  SizedBox(height: context.hp(1.8)),

                  _SectionCard(
                    title: 'Comments',
                    subtitle: 'Optional',
                    child: TextField(
                      maxLines: 5,
                      minLines: 4,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        color: theme.textPrimary,
                      ),
                      onChanged: (value) => context.read<ReturnClaimBloc>().add(
                        DescriptionChanged(value),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Tell us what happened…',
                        hintStyle: TextStyle(
                          fontSize: context.sp(13),
                          color: theme.textSecondary.withValues(alpha: 0.7),
                        ),
                        filled: true,
                        fillColor: theme.background,
                        contentPadding: EdgeInsets.all(context.wp(3.5)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(12),
                          ),
                          borderSide: BorderSide(color: theme.border),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(12),
                          ),
                          borderSide: BorderSide(color: theme.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            context.radius(12),
                          ),
                          borderSide: BorderSide(
                            color: theme.navy,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// White rounded card that wraps every section of the form.
class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailing;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: theme.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: context.hp(0.3)),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2.5),
                    vertical: context.hp(0.4),
                  ),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: Text(
                    trailing!,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: theme.navy,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: context.hp(1.6)),
          child,
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final String productName;
  final String productImage;
  final int quantity;
  final double itemPrice;
  final double itemTotalAmount;
  final double refundAmount;

  const _ProductCard({
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.itemPrice,
    required this.itemTotalAmount,
    required this.refundAmount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final size = context.wp(20);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(3.5)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: theme.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(context.radius(12)),
            child: Container(
              width: size,
              height: size,
              color: theme.background,
              child: Image.network(
                productImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.image_not_supported_outlined,
                  color: theme.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(width: context.wp(3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Item to return',
                  style: TextStyle(
                    fontSize: context.sp(11.5),
                    fontWeight: FontWeight.w600,
                    color: theme.textSecondary,
                  ),
                ),
                SizedBox(height: context.hp(0.3)),
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(15),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                if (itemTotalAmount > 0 || itemPrice > 0) ...[
                  SizedBox(height: context.hp(0.4)),
                  Text(
                    itemTotalAmount > 0
                        ? 'Paid ₹${itemTotalAmount.toStringAsFixed(2)}'
                        : 'Price ₹${itemPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ],
                if (refundAmount > 0) ...[
                  SizedBox(height: context.hp(0.3)),
                  Text(
                    'Refund ₹${refundAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      fontWeight: FontWeight.w800,
                      color: theme.success,
                    ),
                  ),
                ],
                SizedBox(height: context.hp(0.8)),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2.5),
                    vertical: context.hp(0.4),
                  ),
                  decoration: BoxDecoration(
                    color: theme.background,
                    borderRadius: BorderRadius.circular(context.radius(8)),
                  ),
                  child: Text(
                    'Ordered: $quantity',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w700,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int maxQuantity;
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantityStepper({
    required this.maxQuantity,
    required this.quantity,
    required this.onChanged,
  });

  Widget _btn(BuildContext context, IconData icon, VoidCallback? onTap) {
    final theme = context.appTheme;
    final enabled = onTap != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(10)),
      child: Container(
        width: context.wp(10.5),
        height: context.wp(10.5),
        decoration: BoxDecoration(
          color: enabled ? theme.navy : theme.background,
          borderRadius: BorderRadius.circular(context.radius(10)),
        ),
        child: Icon(
          icon,
          size: context.sp(20),
          color: enabled ? theme.white : theme.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(context.wp(1.2)),
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: BorderRadius.circular(context.radius(14)),
            border: Border.all(color: theme.border, width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _btn(
                context,
                Icons.remove_rounded,
                quantity > 1 ? () => onChanged(quantity - 1) : null,
              ),
              SizedBox(
                width: context.wp(14),
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(18),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              _btn(
                context,
                Icons.add_rounded,
                quantity < maxQuantity ? () => onChanged(quantity + 1) : null,
              ),
            ],
          ),
        ),
        SizedBox(width: context.wp(3.5)),
        Text(
          'out of $maxQuantity ordered',
          style: TextStyle(
            fontSize: context.sp(12.5),
            color: theme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _IssueTile extends StatelessWidget {
  final _IssueType type;
  final bool selected;
  final VoidCallback onTap;

  const _IssueTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(14)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(context.wp(3)),
        decoration: BoxDecoration(
          color: selected
              ? theme.navy.withValues(alpha: 0.07)
              : theme.white,
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(
            color: selected ? theme.navy : theme.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: context.wp(9),
                  height: context.wp(9),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.navy
                        : theme.navy.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(10)),
                  ),
                  child: Icon(
                    type.icon,
                    size: context.sp(18),
                    color: selected ? theme.white : theme.navy,
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: context.sp(20),
                    color: theme.navy,
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(13.5),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
                Text(
                  type.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(11),
                    color: theme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EvidenceSection extends StatelessWidget {
  final List<File> images;

  const _EvidenceSection({required this.images});

  Future<void> _addPhoto(BuildContext context) async {
    FocusScope.of(context).unfocus();

    // Camera / Gallery chooser
    final source = await showImageSourceBottomSheet(context);

    if (source == null || !context.mounted) {
      return;
    }

    context.read<ReturnClaimBloc>().add(AddEvidenceImagePressed(source));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReturnClaimBloc>();

    return Row(
      children: List.generate(3, (index) {
        final hasImage = index < images.length;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 2 ? 0 : context.wp(2.5)),
            child: AspectRatio(
              aspectRatio: 1,
              child: hasImage
                  ? _SelectedImageBox(
                      image: images[index],
                      onRemove: () => bloc.add(RemoveEvidenceImage(index)),
                    )
                  : _AddImageBox(onTap: () => _addPhoto(context)),
            ),
          ),
        );
      }),
    );
  }
}

class _AddImageBox extends StatelessWidget {
  final VoidCallback onTap;

  const _AddImageBox({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(14)),
      child: Container(
        decoration: BoxDecoration(
          color: theme.navy.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(context.radius(14)),
          border: Border.all(
            color: theme.navy.withValues(alpha: 0.35),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: context.sp(24),
              color: theme.navy,
            ),
            SizedBox(height: context.hp(0.6)),
            Text(
              'Add photo',
              style: TextStyle(
                fontSize: context.sp(11.5),
                fontWeight: FontWeight.w700,
                color: theme.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedImageBox extends StatelessWidget {
  final File image;
  final VoidCallback onRemove;

  const _SelectedImageBox({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(context.radius(14)),
          child: Image.file(image, fit: BoxFit.cover),
        ),
        Positioned(
          top: context.wp(1.2),
          right: context.wp(1.2),
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: context.wp(6.5),
              height: context.wp(6.5),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                size: context.sp(16),
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmitBar extends StatelessWidget {
  final bool isSubmitting;
  final int returnQuantity;
  final String? claimType;
  final VoidCallback onPressed;

  const _SubmitBar({
    required this.isSubmitting,
    required this.returnQuantity,
    required this.claimType,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final itemText = returnQuantity == 1 ? '1 item' : '$returnQuantity items';
    final summary = claimType == null
        ? '$itemText · Select a reason'
        : '$itemText · $claimType';

    return Container(
      decoration: BoxDecoration(
        color: theme.white,
        border: Border(top: BorderSide(color: theme.border, width: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.2),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Your request',
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        color: theme.textSecondary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(13.5),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: context.hp(6.2),
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : onPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.navy,
                      foregroundColor: theme.white,
                      disabledBackgroundColor: theme.navy.withValues(
                        alpha: 0.5,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(context.radius(14)),
                      ),
                    ),
                    child: isSubmitting
                        ? SizedBox(
                            width: context.wp(5),
                            height: context.wp(5),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: theme.white,
                            ),
                          )
                        : Text(
                            'Submit claim',
                            style: TextStyle(
                              fontSize: context.sp(15),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}