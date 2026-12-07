import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';

class _FilterSection {
  final String key;
  final String title;
  final bool active;

  const _FilterSection({
    required this.key,
    required this.title,
    required this.active,
  });
}

class DiscoverFilterBottomSheet extends StatefulWidget {
  final List<dynamic> categories;
  final String? selectedCategoryId;
  final void Function(String categoryId)? onCategoryChanged;

  final String? selectedSortBy;

  final List<dynamic> brands;

  final List<String> selectedBrands;

  final int? minPrice;
  final int? maxPrice;
  final int? selectedRating;

  final bool expressDelivery;
  final bool expressAvailable;

  final void Function({
    required List<String> brands,
    required int? minPrice,
    required int? maxPrice,
    required int? rating,
    required bool expressDelivery,
    required String? sortBy,
  })
  onApply;

  final VoidCallback onClear;

  const DiscoverFilterBottomSheet({
    super.key,
    this.categories = const [],
    this.selectedCategoryId,
    this.onCategoryChanged,
    this.selectedSortBy,
    required this.brands,
    required this.selectedBrands,
    required this.minPrice,
    required this.maxPrice,
    required this.selectedRating,
    required this.expressDelivery,
    this.expressAvailable = true,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<DiscoverFilterBottomSheet> createState() =>
      _DiscoverFilterBottomSheetState();
}

class _DiscoverFilterBottomSheetState extends State<DiscoverFilterBottomSheet> {
  static const String _sortLowToHigh = 'price_low_to_high';
  static const String _sortHighToLow = 'price_high_to_low';

  static const String _keyCategory = 'category';
  static const String _keyBrands = 'brands';
  static const String _keyPrice = 'price';
  static const String _keyRating = 'rating';
  static const String _keyExpress = 'express';

  String? _categoryId;
  String? _sortBy;

  late Set<String> _selectedBrands;

  int _minPrice = 0;
  int _maxPrice = 1000;

  int? _selectedRating;

  late bool _expressDelivery;

  late String _selectedSection;

  bool get _categoryEnabled => widget.categories.isNotEmpty;

  @override
  void initState() {
    super.initState();

    _categoryId = widget.selectedCategoryId;
    _sortBy = widget.selectedSortBy;

    _selectedBrands = widget.selectedBrands.toSet();

    _minPrice = widget.minPrice ?? 0;
    _maxPrice = widget.maxPrice ?? 1000;

    if (_minPrice > _maxPrice) {
      _minPrice = 0;
      _maxPrice = 1000;
    }

    _selectedRating = widget.selectedRating;

    _expressDelivery = widget.expressAvailable && widget.expressDelivery;

    _selectedSection = _categoryEnabled ? _keyCategory : _keyBrands;
  }

  bool get _hasCategoryChange {
    return _categoryId != null && _categoryId != widget.selectedCategoryId;
  }

  bool get _hasPriceFilter {
    return _minPrice > 0 || _maxPrice < 1000 || _sortBy != null;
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

  List<_FilterSection> get _sections {
    return [
      if (_categoryEnabled)
        _FilterSection(
          key: _keyCategory,
          title: 'Category',
          active: _hasCategoryChange,
        ),
      _FilterSection(
        key: _keyBrands,
        title: 'Brands',
        active: _hasBrandFilter,
      ),
      _FilterSection(key: _keyPrice, title: 'Price', active: _hasPriceFilter),
      _FilterSection(
        key: _keyRating,
        title: 'Rating',
        active: _hasRatingFilter,
      ),
      if (widget.expressAvailable)
        _FilterSection(
          key: _keyExpress,
          title: 'Express',
          active: _hasExpressFilter,
        ),
    ];
  }

  void _applyFilters() {
    final id = _categoryId;

    if (id != null && id != widget.selectedCategoryId) {
      widget.onCategoryChanged?.call(id);
    }

    widget.onApply(
      brands: _selectedBrands.toList(),
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      rating: _selectedRating,
      expressDelivery: widget.expressAvailable && _expressDelivery,
      sortBy: _sortBy,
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

      _sortBy = null;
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
          Divider(
            height: 1,
            thickness: 1,
            color: context.appTheme.textSecondary.withValues(alpha: 0.12),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
        context.hp(1.6),
        context.wp(3),
        context.hp(0.8),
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
      width: context.wp(31),
      decoration: BoxDecoration(
        color: context.appTheme.background,
        border: Border(
          right: BorderSide(
            color: context.appTheme.textSecondary.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            for (final section in _sections)
              _buildMenuItem(
                context,
                sectionKey: section.key,
                title: section.title,
                selected: section.active,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required String sectionKey,
    required String title,
    required bool selected,
  }) {
    final isActive = _selectedSection == sectionKey;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedSection = sectionKey;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(3),
          vertical: context.hp(1.7),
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
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? context.appTheme.primary
                      : context.appTheme.textPrimary,
                ),
              ),
            ),
            if (selected) ...[
              SizedBox(width: context.wp(1)),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.appTheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRightContent(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.wp(4),
          context.hp(1.4),
          context.wp(4),
          0,
        ),
        child: _buildSectionContent(context),
      ),
    );
  }

  Widget _buildSectionContent(BuildContext context) {
    switch (_selectedSection) {
      case _keyCategory:
        return _buildCategories(context);

      case _keyBrands:
        return _buildBrands(context);

      case _keyPrice:
        return _buildPrice(context);

      case _keyRating:
        return _buildRating(context);

      case _keyExpress:
        return _buildExpressDelivery(context);

      default:
        return const SizedBox();
    }
  }

  Widget _radioIndicator(BuildContext context, bool selected) {
    final theme = context.appTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected
              ? theme.navy
              : theme.textSecondary.withValues(alpha: 0.45),
          width: selected ? 2 : 1.5,
        ),
      ),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: selected ? 10 : 0,
          height: selected ? 10 : 0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.navy,
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Category',
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: theme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(0.3)),
        Text(
          'Choose one category',
          style: TextStyle(
            fontSize: context.sp(12),
            color: theme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: context.hp(1.5)),
            itemCount: widget.categories.length,
            separatorBuilder: (_, __) => SizedBox(height: context.hp(0.9)),
            itemBuilder: (context, index) {
              final c = widget.categories[index];
              final String id = c.id as String;
              final String name = c.name as String;
              final bool isSelected = id == _categoryId;

              return InkWell(
                borderRadius: BorderRadius.circular(context.radius(12)),
                onTap: () {
                  if (id == _categoryId) return;
                  setState(() {
                    _categoryId = id;
                    _selectedBrands.clear();
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(1.3),
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.navy.withValues(alpha: 0.08)
                        : theme.white,
                    borderRadius: BorderRadius.circular(context.radius(12)),
                    border: Border.all(
                      color: isSelected
                          ? theme.navy
                          : theme.textSecondary.withValues(alpha: 0.18),
                      width: isSelected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      _radioIndicator(context, isSelected),
                      SizedBox(width: context.wp(2.8)),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isSelected
                                ? theme.navy
                                : theme.textPrimary,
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

  Widget _buildBrands(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Brands',
          style: TextStyle(
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(1.2)),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: context.hp(1.5)),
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
    final theme = context.appTheme;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.only(bottom: context.hp(1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Range',
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(1.4)),
          Row(
            children: [
              Expanded(
                child: _priceAmountBox(
                  context,
                  title: 'Min Amount',
                  amount: _minPrice,
                ),
              ),
              SizedBox(width: context.wp(2.5)),
              Expanded(
                child: _priceAmountBox(
                  context,
                  title: 'Max Amount',
                  amount: _maxPrice,
                ),
              ),
            ],
          ),
          SizedBox(height: context.hp(1)),
          RangeSlider(
            min: 0,
            max: 1000,
            divisions: 20,
            values: RangeValues(_minPrice.toDouble(), _maxPrice.toDouble()),
            activeColor: theme.navy,
            inactiveColor: theme.textSecondary.withValues(alpha: 0.2),
            onChanged: (RangeValues values) {
              setState(() {
                _minPrice = values.start.round();
                _maxPrice = values.end.round();
              });
            },
          ),
          SizedBox(height: context.hp(1.2)),
          Text(
            'Sort by Price',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(1.2)),
          _sortOption(
            context,
            title: 'Low to High',
            icon: Icons.arrow_upward_rounded,
            value: _sortLowToHigh,
          ),
          SizedBox(height: context.hp(1)),
          _sortOption(
            context,
            title: 'High to Low',
            icon: Icons.arrow_downward_rounded,
            value: _sortHighToLow,
          ),
        ],
      ),
    );
  }

  Widget _priceAmountBox(
    BuildContext context, {
    required String title,
    required int amount,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(2.5),
        vertical: context.hp(1),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w500,
              color: context.appTheme.textSecondary,
            ),
          ),
          SizedBox(height: context.hp(0.3)),
          Text(
            '₹$amount',
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
              color: context.appTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sortOption(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String value,
  }) {
    final theme = context.appTheme;
    final bool isSelected = _sortBy == value;

    return InkWell(
      borderRadius: BorderRadius.circular(context.radius(12)),
      onTap: () {
        setState(() {
          _sortBy = isSelected ? null : value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(3),
          vertical: context.hp(1.3),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.navy.withValues(alpha: 0.08)
              : theme.white,
          borderRadius: BorderRadius.circular(context.radius(12)),
          border: Border.all(
            color: isSelected
                ? theme.navy
                : theme.textSecondary.withValues(alpha: 0.18),
            width: isSelected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            _radioIndicator(context, isSelected),
            SizedBox(width: context.wp(2.8)),
            Icon(
              icon,
              size: context.sp(18),
              color: isSelected ? theme.navy : theme.textPrimary,
            ),
            SizedBox(width: context.wp(2)),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? theme.navy : theme.textPrimary,
                ),
              ),
            ),
          ],
        ),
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
            fontSize: context.sp(18),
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
        SizedBox(height: context.hp(1.6)),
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
            padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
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
    final int selectedRating = _selectedRating ?? 0;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRating = rating;
        });
      },
      child: Icon(
        Icons.star_rounded,
        size: context.sp(30),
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
            fontSize: context.sp(18),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(1.6)),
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
        context.hp(1.3),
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