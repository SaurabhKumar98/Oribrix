import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/widgets/product_card.dart';

class SpecsTabSection extends StatefulWidget {
  const SpecsTabSection({super.key});

  @override
  State<SpecsTabSection> createState() => _SpecsTabSectionState();
}

class _SpecsTabSectionState extends State<SpecsTabSection> {
  static const int _collapsedCount = 4;

  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product?.product;

        if (product == null) {
          return const SizedBox.shrink();
        }

        final overview = <MapEntry<String, String>>[
          MapEntry('Brand', product.brand),
          MapEntry('Category', product.category),
          MapEntry('Sub category', product.subCategory),
        ].where((e) => e.value.trim().isNotEmpty).toList();

        final attributes = product.attributes;
        final bool canCollapse = attributes.length > _collapsedCount;
        final visibleAttributes = (_expanded || !canCollapse)
            ? attributes
            : attributes.take(_collapsedCount).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ProductSectionTitle(
              title: 'Product details',
              subtitle: 'Everything you need to know',
            ),
            SizedBox(height: context.hp(1.4)),
            ProductCard(
              padding: EdgeInsets.zero,
              child: AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < overview.length; i++) ...[
                      _SpecRow(
                        label: overview[i].key,
                        value: overview[i].value,
                      ),
                      if (i != overview.length - 1) const _SpecDivider(),
                    ],
                    if (attributes.isNotEmpty) ...[
                      if (overview.isNotEmpty) const _SpecDivider(),
                      Container(
                        width: double.infinity,
                        color: context.appTheme.primary.withValues(alpha: 0.05),
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(4),
                          vertical: context.hp(1.1),
                        ),
                        child: Text(
                          'Specifications',
                          style: TextStyle(
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w700,
                            color: context.appTheme.primary,
                          ),
                        ),
                      ),
                      for (int i = 0; i < visibleAttributes.length; i++) ...[
                        if (i != 0) const _SpecDivider(),
                        _SpecRow(
                          label: visibleAttributes[i].name,
                          value: visibleAttributes[i].value,
                        ),
                      ],
                      if (canCollapse) ...[
                        const _SpecDivider(),
                        InkWell(
                          onTap: () => setState(() => _expanded = !_expanded),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: context.hp(1.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _expanded
                                      ? 'Show less'
                                      : 'Show all ${attributes.length} specifications',
                                  style: TextStyle(
                                    fontSize: context.sp(13),
                                    fontWeight: FontWeight.w700,
                                    color: context.appTheme.primary,
                                  ),
                                ),
                                SizedBox(width: context.wp(1)),
                                AnimatedRotation(
                                  turns: _expanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 250),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: context.sp(20),
                                    color: context.appTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;

  const _SpecRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.textSecondary,
              ),
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: context.sp(13.5),
                fontWeight: FontWeight.w600,
                color: context.appTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecDivider extends StatelessWidget {
  const _SpecDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: context.appTheme.border.withValues(alpha: 0.5),
    );
  }
}