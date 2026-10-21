import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';
import 'package:housizy/features/profile/presentation/widgets/refer_earn/vouchor_card.dart';

class VouchersSection extends StatefulWidget {
  final List<ReferralVoucher> vouchers;
  const VouchersSection({super.key, required this.vouchers});

  @override
  State<VouchersSection> createState() => _VouchersSectionState();
}

class _VouchersSectionState extends State<VouchersSection> {
  VoucherStatus? _filter; // null = All

  int _count(VoucherStatus s) =>
      widget.vouchers.where((v) => v.status == s).length;

  @override
  Widget build(BuildContext context) {
    final list = _filter == null
        ? widget.vouchers
        : widget.vouchers.where((v) => v.status == _filter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'YOUR VOUCHERS',
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.bold,
            color: context.appTheme.black,
            letterSpacing: 1,
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip('All (${widget.vouchers.length})', null),
              _chip('Active (${_count(VoucherStatus.active)})',
                  VoucherStatus.active),
              _chip('Used (${_count(VoucherStatus.used)})', VoucherStatus.used),
              _chip('Expired (${_count(VoucherStatus.expired)})',
                  VoucherStatus.expired),
            ],
          ),
        ),
        SizedBox(height: context.hp(1.5)),
        if (list.isEmpty)
          _emptyState(context)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, __) => SizedBox(height: context.hp(1.5)),
            itemBuilder: (_, i) => VoucherCard(voucher: list[i]),
          ),
      ],
    );
  }

  Widget _chip(String label, VoucherStatus? status) {
    final selected = _filter == status;
    return Padding(
      padding: EdgeInsets.only(right: context.wp(2)),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        labelStyle: TextStyle(
          fontSize: context.sp(12),
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : context.appTheme.black,
        ),
        selectedColor: Theme.of(context).primaryColor,
        backgroundColor: context.appTheme.white,
        side: BorderSide(color: context.appTheme.border),
        onSelected: (_) => setState(() => _filter = status),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: context.hp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Column(
        children: [
          Icon(Icons.confirmation_number_outlined,
              size: context.sp(36), color: Colors.grey),
          SizedBox(height: context.hp(1)),
          Text(
            'No vouchers here yet',
            style: TextStyle(
              fontSize: context.sp(13),
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}