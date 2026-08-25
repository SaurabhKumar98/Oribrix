import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';
import 'package:housizy/features/profile/presentation/widgets/return_claim/claim_type_chip.dart';

class ReturnClaimScreen extends StatelessWidget {
  final String orderId;
  final String itemId;
  final String vendorProductId;
  final String productName;
  final String productImage;
  final int quantity;

  const ReturnClaimScreen({
    super.key,
    required this.orderId,
    required this.itemId,
    required this.vendorProductId,
    required this.productName,
    required this.productImage,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReturnClaimBloc(
        sl<ReturnClaimRepository>(),
        orderId: orderId,
        itemId: itemId,
        vendorProductId: vendorProductId,
        maxQuantity: quantity,
      ),
      child: _ReturnClaimView(
        productName: productName,
        productImage: productImage,
        quantity: quantity,
      ),
    );
  }
}

class _ReturnClaimView extends StatelessWidget {
  final String productName;
  final String productImage;
  final int quantity;

  const _ReturnClaimView({
    required this.productName,
    required this.productImage,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReturnClaimBloc, ReturnClaimState>(
      listener: (context, state) {
        if (state.isSubmitted) {
          AppToast.success(context, 'Return request submitted successfully');

          context.push(AppRoutes.returnHistory);
        }

        if (state.errorMessage != null &&
            state.errorMessage!.trim().isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: AppAppBar(title: 'Return / Claim'),

          bottomNavigationBar: _SubmitButton(
            isSubmitting: state.isSubmitting,
            onPressed: () {
              FocusScope.of(context).unfocus();

              context.read<ReturnClaimBloc>().add(const SubmitClaimPressed());
            },
          ),

          body: SingleChildScrollView(
            padding: EdgeInsets.all(context.wp(4)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(context, 'PRODUCT'),

                SizedBox(height: context.hp(1)),

                _ProductPreview(
                  productName: productName,
                  productImage: productImage,
                  quantity: quantity,
                ),

                SizedBox(height: context.hp(2.5)),

                _sectionTitle(context, 'RETURN QUANTITY'),

                SizedBox(height: context.hp(1)),

                _QuantitySelector(
                  maxQuantity: quantity,
                  quantity: state.returnQuantity,
                  onChanged: (value) {
                    context.read<ReturnClaimBloc>().add(
                      ReturnQuantityChanged(value),
                    );
                  },
                ),

                SizedBox(height: context.hp(2.5)),

                _sectionTitle(context, 'ISSUE TYPE'),

                SizedBox(height: context.hp(1.5)),

                Wrap(
                  spacing: context.wp(2),
                  runSpacing: context.hp(1),
                  children:
                      const [
                        'Wrong Quantity',
                        'Damaged',
                        'Wrong item',
                        'Return',
                      ].map((type) {
                        return _ClaimTypeItem(type: type);
                      }).toList(),
                ),

                SizedBox(height: context.hp(2.5)),

                _sectionTitle(context, 'PHOTO EVIDENCE'),

                SizedBox(height: context.hp(1)),

                Text(
                  'Add up to 3 photos showing the issue.',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: context.appTheme.textSecondary,
                  ),
                ),

                SizedBox(height: context.hp(1.5)),

                _EvidenceSection(images: state.selectedImages),

                SizedBox(height: context.hp(2.5)),

                _sectionTitle(context, 'COMMENTS'),

                SizedBox(height: context.hp(1)),

                TextField(
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  onChanged: (value) {
                    context.read<ReturnClaimBloc>().add(
                      DescriptionChanged(value),
                    );
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Describe the damage, shortage, wrong item or return reason...',
                    filled: true,
                    fillColor: context.appTheme.white,
                    contentPadding: EdgeInsets.all(context.wp(4)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(20)),
                      borderSide: BorderSide(color: context.appTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(20)),
                      borderSide: BorderSide(color: context.appTheme.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(20)),
                      borderSide: BorderSide(
                        color: context.appTheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: context.hp(3)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: context.sp(13),
        fontWeight: FontWeight.bold,
        color: context.appTheme.textPrimary,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isSubmitting;
  final VoidCallback onPressed;

  const _SubmitButton({required this.isSubmitting, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(1),
          context.wp(4),
          context.hp(1),
        ),
        child: SizedBox(
          height: context.hp(7),
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appTheme.primary,
              disabledBackgroundColor: context.appTheme.primary.withValues(
                alpha: .5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radius(40)),
              ),
            ),
            child: isSubmitting
                ? SizedBox(
                    width: context.wp(5),
                    height: context.wp(5),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: context.appTheme.white,
                    ),
                  )
                : Text(
                    'Submit claim',
                    style: TextStyle(
                      fontSize: context.sp(17),
                      fontWeight: FontWeight.w700,
                      color: context.appTheme.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProductPreview extends StatelessWidget {
  final String productName;
  final String productImage;
  final int quantity;

  const _ProductPreview({
    required this.productName,
    required this.productImage,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.wp(3)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(context.radius(12)),
            child: Image.network(
              productImage,
              width: context.wp(20),
              height: context.wp(20),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return Container(
                  width: context.wp(20),
                  height: context.wp(20),
                  color: context.appTheme.border,
                  child: const Icon(Icons.image_not_supported_outlined),
                );
              },
            ),
          ),

          SizedBox(width: context.wp(3)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(17),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),

                SizedBox(height: context.hp(.7)),

                Text(
                  'Ordered quantity: $quantity',
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w600,
                    color: context.appTheme.textSecondary,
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

class _QuantitySelector extends StatelessWidget {
  final int maxQuantity;
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantitySelector({
    required this.maxQuantity,
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(14)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Quantity',
              style: TextStyle(
                fontSize: context.sp(15),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary,
              ),
            ),
          ),

          IconButton(
            onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),

          Text(
            '$quantity',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),

          IconButton(
            onPressed: quantity < maxQuantity
                ? () => onChanged(quantity + 1)
                : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _ClaimTypeItem extends StatelessWidget {
  final String type;

  const _ClaimTypeItem({required this.type});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReturnClaimBloc>().state;

    return claimTypeChip(
      title: type,
      selected: state.selectedClaimType == type,
      onTap: () {
        context.read<ReturnClaimBloc>().add(ClaimTypeChanged(type));
      },
    );
  }
}

class _EvidenceSection extends StatelessWidget {
  final List<File> images;

  const _EvidenceSection({required this.images});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReturnClaimBloc>();

    return Row(
      children: List.generate(3, (index) {
        final hasImage = index < images.length;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 2 ? 0 : context.wp(2)),
            child: hasImage
                ? _SelectedImageBox(
                    image: images[index],
                    onRemove: () {
                      bloc.add(RemoveEvidenceImage(index));
                    },
                  )
                : _AddImageBox(
                    onTap: () {
                      bloc.add(const AddEvidenceImagePressed());
                    },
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(16)),
      child: Container(
        height: context.wp(27),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(16)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_outlined,
              size: context.sp(27),
              color: context.appTheme.primary,
            ),

            SizedBox(height: context.hp(.8)),

            Text(
              'Add Photo',
              style: TextStyle(
                fontSize: context.sp(11),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textSecondary,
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
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(context.radius(16)),
          child: Image.file(
            image,
            width: double.infinity,
            height: context.wp(27),
            fit: BoxFit.cover,
          ),
        ),

        Positioned(
          top: context.wp(1),
          right: context.wp(1),
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: context.wp(7),
              height: context.wp(7),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: context.sp(17),
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
