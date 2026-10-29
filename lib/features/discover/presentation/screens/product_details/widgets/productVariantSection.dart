import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/discover/domain/models/product_details/product_details_response_model.dart'; // adjust path if different

class ProductVariantSection extends StatelessWidget {
  final String unit;
  final List<AdditionalAttributeModel> attributes;
  final String activeProductId;
  final Map<String, int> selected;
  final void Function(int index, AdditionalAttributeModel attribute) onSelected;

  const ProductVariantSection({
    super.key,
    required this.unit,
    required this.attributes,
    required this.activeProductId,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (unit.isEmpty && attributes.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = context.appTheme;

    final Map<String, List<MapEntry<int, AdditionalAttributeModel>>> groups =
        {};
    for (var i = 0; i < attributes.length; i++) {
      groups
          .putIfAbsent(attributes[i].name, () => [])
          .add(MapEntry(i, attributes[i]));
    }
    final groupList = groups.entries.toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unit.isNotEmpty) _UnitRow(unit: unit),
          if (unit.isNotEmpty && groupList.isNotEmpty)
            SizedBox(height: context.hp(1.8)),
          for (var g = 0; g < groupList.length; g++) ...[
            _buildGroup(context, groupList[g].key, groupList[g].value),
            if (g != groupList.length - 1) SizedBox(height: context.hp(1.8)),
          ],
        ],
      ),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    String name,
    List<MapEntry<int, AdditionalAttributeModel>> entries,
  ) {
    final theme = context.appTheme;
    final chosen = _chosenEntry(name, entries);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${name.isEmpty ? 'Option' : name}: ',
                style: TextStyle(
                  fontSize: context.sp(14),
                  color: theme.textSecondary,
                ),
              ),
              TextSpan(
                text: chosen.value.value,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w800,
                  color: theme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.map((e) {
              return Padding(
                padding: EdgeInsets.only(right: context.wp(3)),
                child: _VariantTile(
                  attribute: e.value,
                  isSelected: e.key == chosen.key,
                  onTap: () => onSelected(e.key, e.value),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  MapEntry<int, AdditionalAttributeModel> _chosenEntry(
    String groupName,
    List<MapEntry<int, AdditionalAttributeModel>> entries,
  ) {
    for (final e in entries) {
      final id = e.value.productId;
      if (id != null && id.isNotEmpty && id == activeProductId) return e;
    }
    final index = selected[groupName];
    if (index != null) {
      for (final e in entries) {
        if (e.key == index) return e;
      }
    }
    return entries.first;
  }
}

class _UnitRow extends StatelessWidget {
  final String unit;
  const _UnitRow({required this.unit});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Sold per: ',
            style: TextStyle(
              fontSize: context.sp(14),
              color: theme.textSecondary,
            ),
          ),
          TextSpan(
            text: unit,
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _VariantTile extends StatelessWidget {
  final AdditionalAttributeModel attribute;
  final bool isSelected;
  final VoidCallback onTap;

  const _VariantTile({
    required this.attribute,
    required this.isSelected,
    required this.onTap,
  });

  String _money(double v) {
    final whole = v == v.roundToDouble();
    return '₹${whole ? v.toStringAsFixed(0) : v.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final accent = Theme.of(context).colorScheme.primary;

    final price = attribute.sellingPrice;
    final mrp = attribute.mrp;
    final stock = attribute.stockQuantity;
    final hasPrice = price != null && price > 0;
    final hasMrp = hasPrice && mrp != null && mrp > price;
    final outOfStock = stock != null && stock <= 0;
    final hasImage = attribute.image.isNotEmpty;

    final borderColor =
        isSelected ? accent : theme.border.withValues(alpha: 0.9);
    final borderWidth = isSelected ? 2.0 : 1.0;

    // No image: simple pill.
    if (!hasImage) {
      return GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: outOfStock ? 0.5 : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(
              horizontal: context.wp(4),
              vertical: context.hp(1),
            ),
            decoration: BoxDecoration(
              color: isSelected ? accent.withValues(alpha: 0.08) : theme.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Text(
              attribute.value,
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: theme.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    // With image: swatch tile.
    final tileSize = context.wp(18);

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: outOfStock ? 0.5 : 1,
        child: SizedBox(
          width: tileSize + 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: tileSize + 8,
                height: tileSize + 8,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: theme.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: borderWidth),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    attribute.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: theme.background,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: tileSize * 0.4,
                        color: theme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.hp(0.6)),
              Text(
                attribute.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: context.sp(12.5),
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: theme.textPrimary,
                ),
              ),
              if (hasPrice)
                Text(
                  _money(price),
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
              if (hasMrp)
                Text(
                  _money(mrp),
                  style: TextStyle(
                    fontSize: context.sp(11),
                    color: theme.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (outOfStock)
                Text(
                  'Out of stock',
                  style: TextStyle(
                    fontSize: context.sp(10.5),
                    color: Colors.red.shade700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}