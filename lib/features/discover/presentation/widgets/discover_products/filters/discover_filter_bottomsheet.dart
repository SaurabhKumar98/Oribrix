import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class DiscoverFilterBottomSheet extends StatefulWidget {
  final List<dynamic> brands;

  final List<String> selectedBrands;

  final int? minPrice;
  final int? maxPrice;
  final int? selectedRating;

  final bool expressDelivery;

  final void Function({
    required List<String> brands,
    required int? minPrice,
    required int? maxPrice,
    required int? rating,
    required bool expressDelivery,
  })
  onApply;

  final VoidCallback onClear;

  const DiscoverFilterBottomSheet({
    super.key,
    required this.brands,
    required this.selectedBrands,
    required this.minPrice,
    required this.maxPrice,
    required this.selectedRating,
    required this.expressDelivery,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<DiscoverFilterBottomSheet> createState() =>
      _DiscoverFilterBottomSheetState();
}

class _DiscoverFilterBottomSheetState extends State<DiscoverFilterBottomSheet> {
  late Set<String> _selectedBrands;

  int _minPrice = 0;
  int _maxPrice = 1000;

  int? _selectedRating;

  late bool _expressDelivery;

  int _selectedSection = 0;

  @override
  void initState() {
    super.initState();

    _selectedBrands = widget.selectedBrands.toSet();

    _minPrice = widget.minPrice ?? 0;
    _maxPrice = widget.maxPrice ?? 1000;

    if (_minPrice > _maxPrice) {
      _minPrice = 0;
      _maxPrice = 1000;
    }

    _selectedRating = widget.selectedRating;

    _expressDelivery = widget.expressDelivery;
  }

  bool get _hasPriceFilter {
    return _minPrice > 0 || _maxPrice < 1000;
  }

  bool get _hasRatingFilter {
    return _selectedRating != null;
  }

  bool get _hasExpressFilter {
    return _expressDelivery;
  }

  bool get _hasBrandFilter {
    return _selectedBrands.isNotEmpty;
  }

  void _applyFilters() {
    widget.onApply(
      brands: _selectedBrands.toList(),
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      rating: _selectedRating,
      expressDelivery: _expressDelivery,
    );

    context.pop();
  }

  void _clearFilters() {
    setState(() {
      _selectedBrands.clear();

      _minPrice = 0;
      _maxPrice = 1000;

      _selectedRating = null;

      _expressDelivery = false;
    });

    widget.onClear();

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Container(
      height: height * 0.78,
      decoration: BoxDecoration(
        color: context.appTheme.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(24)),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: Row(
              children: [_buildLeftMenu(context), _buildRightContent(context)],
            ),
          ),
          _buildBottomButtons(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.wp(5),
        context.hp(2),
        context.wp(3),
        context.hp(1.5),
      ),
      child: Row(
        children: [
          Text(
            'Filters',
            style: TextStyle(
              fontSize: context.sp(23),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              context.pop();
            },
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftMenu(BuildContext context) {
    return Container(
      width: context.wp(29),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        border: Border(
          right: BorderSide(
            color: context.appTheme.textSecondary.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Column(
        children: [
          _buildMenuItem(
            context,
            index: 0,
            title: 'Brands',
            selected: _hasBrandFilter,
          ),
          _buildMenuItem(
            context,
            index: 1,
            title: 'Price',
            selected: _hasPriceFilter,
          ),
          _buildMenuItem(
            context,
            index: 2,
            title: 'Rating',
            selected: _hasRatingFilter,
          ),
          _buildMenuItem(
            context,
            index: 3,
            title: 'Express',
            selected: _hasExpressFilter,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required int index,
    required String title,
    required bool selected,
  }) {
    final isActive = _selectedSection == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedSection = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.8),
        ),
        decoration: BoxDecoration(
          color: isActive
              ? context.appTheme.primary.withValues(alpha: 0.08)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              width: 3,
              color: isActive ? context.appTheme.primary : Colors.transparent,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? context.appTheme.primary
                      : context.appTheme.textPrimary,
                ),
              ),
            ),
            if (selected)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appTheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRightContent(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(5),
          vertical: context.hp(1),
        ),
        child: _buildSectionContent(context),
      ),
    );
  }

  Widget _buildSectionContent(BuildContext context) {
    switch (_selectedSection) {
      case 0:
        return _buildBrands(context);

      case 1:
        return _buildPrice(context);

      case 2:
        return _buildRating(context);

      case 3:
        return _buildExpressDelivery(context);

      default:
        return const SizedBox();
    }
  }

  Widget _buildBrands(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Brands',
          style: TextStyle(
            fontSize: context.sp(19),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(1.5)),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: widget.brands.length,
            separatorBuilder: (_, __) {
              return SizedBox(height: context.hp(0.5));
            },
            itemBuilder: (context, index) {
              final brand = widget.brands[index];

              final String brandId = brand.brandId;
              final String brandName = brand.brandName;

              final bool isSelected = _selectedBrands.contains(brandId);

              return InkWell(
                borderRadius: BorderRadius.circular(context.radius(10)),
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedBrands.remove(brandId);
                    } else {
                      _selectedBrands.add(brandId);
                    }
                  });
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: context.hp(0.9)),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: isSelected
                                ? context.appTheme.primary
                                : context.appTheme.textSecondary.withValues(
                                    alpha: 0.4,
                                  ),
                          ),
                          color: isSelected
                              ? context.appTheme.primary
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      SizedBox(width: context.wp(3)),
                      Expanded(
                        child: Text(
                          brandName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(15),
                            color: context.appTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPrice(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Range',
          style: TextStyle(
            fontSize: context.sp(19),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(2)),
        Row(
          children: [
            Expanded(
              child: _priceAmountBox(
                context,
                title: 'Min Amount',
                amount: _minPrice,
              ),
            ),
            SizedBox(width: context.wp(3)),
            Expanded(
              child: _priceAmountBox(
                context,
                title: 'Max Amount',
                amount: _maxPrice,
              ),
            ),
          ],
        ),
        SizedBox(height: context.hp(2)),
        RangeSlider(
          min: 0,
          max: 1000,
          divisions: 20,
          values: RangeValues(_minPrice.toDouble(), _maxPrice.toDouble()),
          activeColor: context.appTheme.primary,
          inactiveColor: context.appTheme.textSecondary.withValues(alpha: 0.2),
          onChanged: (RangeValues values) {
            setState(() {
              _minPrice = values.start.round();
              _maxPrice = values.end.round();
            });
          },
        ),
      ],
    );
  }

  Widget _priceAmountBox(
    BuildContext context, {
    required String title,
    required int amount,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3),
        vertical: context.hp(1.2),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(10)),
        border: Border.all(
          color: context.appTheme.textSecondary.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(12),
              fontWeight: FontWeight.w500,
              color: context.appTheme.textSecondary,
            ),
          ),
          SizedBox(height: context.hp(0.4)),
          Text(
            '₹$amount',
            style: TextStyle(
              fontSize: context.sp(17),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRating(BuildContext context) {
    const int minRating = 1;
    const int maxRating = 5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Product Rating',
          style: TextStyle(
            fontSize: context.sp(19),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        Text(
          'select minimum rating',
          style: TextStyle(
            fontSize: context.sp(12),
            color: context.appTheme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(2)),

        GestureDetector(
          onHorizontalDragUpdate: (details) {
            final RenderBox box = context.findRenderObject() as RenderBox;

            final Offset localPosition = box.globalToLocal(
              details.globalPosition,
            );

            final double startX = context.wp(3);
            final double availableWidth = box.size.width - context.wp(6);

            final double position = (localPosition.dx - startX).clamp(
              0.0,
              availableWidth,
            );

            final double percentage = position / availableWidth;

            final int rating =
                (minRating + (percentage * (maxRating - minRating)))
                    .round()
                    .clamp(minRating, maxRating);

            if (_selectedRating != rating) {
              setState(() {
                _selectedRating = rating;
              });
            }
          },
          onTapUp: (details) {
            final RenderBox box = context.findRenderObject() as RenderBox;

            final Offset localPosition = box.globalToLocal(
              details.globalPosition,
            );

            final double startX = context.wp(3);
            final double availableWidth = box.size.width - context.wp(6);

            final double position = (localPosition.dx - startX).clamp(
              0.0,
              availableWidth,
            );

            final double percentage = position / availableWidth;

            final int rating =
                (minRating + (percentage * (maxRating - minRating)))
                    .round()
                    .clamp(minRating, maxRating);

            setState(() {
              _selectedRating = rating;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.wp(3)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ratingStar(context, 1),
                _ratingStar(context, 2),
                _ratingStar(context, 3),
                _ratingStar(context, 4),
                _ratingStar(context, 5),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _ratingStar(BuildContext context, int rating) {
    final int selectedRating = _selectedRating ?? 1;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRating = rating;
        });
      },
      child: Icon(
        Icons.star_rounded,
        size: context.sp(32),
        color: rating <= selectedRating
            ? Colors.amber
            : context.appTheme.textSecondary.withValues(alpha: 0.18),
      ),
    );
  }

  Widget _buildExpressDelivery(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Express Delivery',
          style: TextStyle(
            fontSize: context.sp(19),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(2)),
        InkWell(
          onTap: () {
            setState(() {
              _expressDelivery = !_expressDelivery;
            });
          },
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: _expressDelivery
                        ? context.appTheme.primary
                        : context.appTheme.textSecondary.withValues(alpha: 0.4),
                  ),
                  color: _expressDelivery
                      ? context.appTheme.primary
                      : Colors.transparent,
                ),
                child: _expressDelivery
                    ? Icon(
                        Icons.check_rounded,
                        size: context.sp(15),
                        color: context.appTheme.white,
                      )
                    : null,
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Text(
                  'Only show products with express delivery',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    color: context.appTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.wp(4),
        context.hp(1.5),
        context.wp(4),
        context.hp(2),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: context.appTheme.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(15)),
                ),
              ),
              onPressed: _clearFilters,
              icon: Icon(Icons.clear, color: context.appTheme.black),
              label: Text(
                'Clear Filters',
                style: TextStyle(
                  color: context.appTheme.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: context.wp(3)),
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.appTheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.radius(15)),
                ),
              ),
              onPressed: _applyFilters,
              icon: Icon(Icons.check, color: context.appTheme.white),
              label: Text(
                'Apply Filters',
                style: TextStyle(
                  color: context.appTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
