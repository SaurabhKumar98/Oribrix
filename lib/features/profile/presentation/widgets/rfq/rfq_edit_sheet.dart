import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/domain/models/rfq/rfq_history_response_model.dart';
import 'package:housizy/features/profile/domain/models/rfq/submit_rfq_request_model.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';

Future<bool?> showRfqEditSheet(BuildContext context, RfqHistory rfq) {
  final bloc = context.read<RfqBloc>();

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appTheme.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.radius(20)),
      ),
    ),
    builder: (sheetContext) {
      return BlocProvider.value(
        value: bloc,
        child: RfqEditSheet(rfq: rfq),
      );
    },
  );
}

class RfqEditSheet extends StatefulWidget {
  final RfqHistory rfq;

  const RfqEditSheet({super.key, required this.rfq});

  @override
  State<RfqEditSheet> createState() => _RfqEditSheetState();
}

class _RfqEditSheetState extends State<RfqEditSheet> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.rfq.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (widget.rfq.products.isEmpty) {
      AppToast.error(context, 'This RFQ has no products to update');
      return;
    }

    final products = <RfqProductRequest>[];
    for (final product in widget.rfq.products) {
      if (product.id.isEmpty) {
        AppToast.error(
          context,
          'This RFQ has a product that cannot be updated',
        );
        return;
      }
      products.add(
        RfqProductRequest(productId: product.id, quantity: product.quantity),
      );
    }

    final id = widget.rfq.id.isNotEmpty ? widget.rfq.id : widget.rfq.rfqId;
    context.read<RfqBloc>().add(
      UpdatePendingRfq(
        rfqId: id,
        notes: _notesController.text.trim(),
        products: products,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return BlocListener<RfqBloc, RfqState>(
      listenWhen: (previous, current) =>
          previous.updateSuccess != current.updateSuccess &&
          current.updateSuccess,
      listener: (context, state) {
        context.read<RfqBloc>().add(const ResetRfqUpdateSuccess());
        Navigator.of(context).pop(true);
      },
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1.2),
            context.wp(4),
            bottom + context.hp(2),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: context.wp(12),
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.appTheme.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                SizedBox(height: context.hp(1.6)),
                Text(
                  'Edit request',
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                SizedBox(height: context.hp(0.4)),
                Text(
                  'You can change the requested price and reason while this RFQ is pending.',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    color: context.appTheme.textSecondary,
                  ),
                ),
                SizedBox(height: context.hp(1.6)),
                Text(
                  'Requested Price & Reason',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
                SizedBox(height: context.hp(0.6)),
                TextField(
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Requesting ₹320/unit because ordering 100 bags',
                    hintStyle: TextStyle(
                      color: context.appTheme.textSecondary.withValues(
                        alpha: 0.6,
                      ),
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                    ),
                    filled: true,
                    fillColor: context.appTheme.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                      borderSide: BorderSide(color: context.appTheme.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                      borderSide: BorderSide(color: context.appTheme.border),
                    ),
                  ),
                ),
                SizedBox(height: context.hp(1.6)),
                ...List.generate(widget.rfq.products.length, (index) {
                  final product = widget.rfq.products[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: context.hp(1.2)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name.isEmpty ? 'Product' : product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                        if (product.realPrice > 0 || product.mrp > 0) ...[
                          SizedBox(height: context.hp(0.2)),
                          Text(
                            [
                              if (product.realPrice > 0)
                                'Price ₹${product.realPrice.toStringAsFixed(2)}',
                              if (product.mrp > 0 &&
                                  product.mrp != product.realPrice)
                                'MRP ₹${product.mrp.toStringAsFixed(2)}',
                            ].join('  ·  '),
                            style: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w700,
                              color: context.appTheme.primary,
                            ),
                          ),
                        ],
                        if (product.availabilityLabel != null) ...[
                          SizedBox(height: context.hp(0.2)),
                          Text(
                            product.availabilityLabel!,
                            style: TextStyle(
                              fontSize: context.sp(12),
                              fontWeight: FontWeight.w600,
                              color: (product.availableStock ?? 0) <= 0
                                  ? context.appTheme.error
                                  : context.appTheme.textSecondary,
                            ),
                          ),
                        ],
                        SizedBox(height: context.hp(0.3)),
                        Text(
                          'Qty ${product.quantity}${product.unit.isEmpty ? '' : ' ${product.unit}'}',
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: context.hp(0.6)),
                BlocBuilder<RfqBloc, RfqState>(
                  buildWhen: (previous, current) =>
                      previous.isUpdating != current.isUpdating,
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: context.hp(5.4),
                      child: ElevatedButton(
                        onPressed: state.isUpdating ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.appTheme.primary,
                          foregroundColor: context.appTheme.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              context.radius(14),
                            ),
                          ),
                        ),
                        child: state.isUpdating
                            ? SizedBox(
                                width: context.wp(5),
                                height: context.wp(5),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: context.appTheme.white,
                                ),
                              )
                            : Text(
                                'Save changes',
                                style: TextStyle(
                                  fontSize: context.sp(14),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
