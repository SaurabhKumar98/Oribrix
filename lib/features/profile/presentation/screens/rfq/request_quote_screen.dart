import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_added_items_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_address_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_document_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_notes_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_suggestion_container.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_suggestion_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/empty_suggestion.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/open_rfq_banner.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_submit_button.dart';

class RfqScreen extends StatelessWidget {
  const RfqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RfqBloc>(
          create: (_) {
            return sl<RfqBloc>()
              ..add(const LoadRfqCategories())
              ..add(const CheckOpenRfq());
          },
        ),
        BlocProvider<AddressBloc>(
          create: (_) {
            return sl<AddressBloc>()..add(const AddressInitialLoaded());
          },
        ),
      ],
      child: const _RfqView(),
    );
  }
}

class _RfqView extends StatefulWidget {
  const _RfqView();

  @override
  State<_RfqView> createState() => _RfqViewState();
}

class _RfqViewState extends State<_RfqView> {
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _productController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final FocusNode _categoryFocusNode = FocusNode();
  final FocusNode _productFocusNode = FocusNode();

  bool _showCategorySuggestions = false;
  bool _showProductSuggestions = false;

  String? _selectedCategoryId;
  String? _selectedProductId;

  String? _selectedProductDescription;
  String? _selectedProductUnit;

  @override
  void initState() {
    super.initState();

    _categoryFocusNode.addListener(() {
      if (_categoryFocusNode.hasFocus) {
        setState(() {
          _showCategorySuggestions = true;
          _showProductSuggestions = false;
        });
      }
    });

    _productFocusNode.addListener(() {
      if (_productFocusNode.hasFocus && _selectedCategoryId != null) {
        setState(() {
          _showProductSuggestions = true;
          _showCategorySuggestions = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _productController.dispose();
    _quantityController.dispose();
    _notesController.dispose();

    _categoryFocusNode.dispose();
    _productFocusNode.dispose();

    super.dispose();
  }

  void _selectCategory(String categoryId, String categoryName) {
    _categoryController.text = categoryName;

    _categoryFocusNode.unfocus();

    setState(() {
      _selectedCategoryId = categoryId;
      _selectedProductId = null;
      _selectedProductDescription = null;
      _selectedProductUnit = null;

      _productController.clear();
      _quantityController.clear();

      _showCategorySuggestions = false;
      _showProductSuggestions = false;
    });

    context.read<RfqBloc>().add(CategorySelected(categoryId));
  }

  void _selectProduct(String productId, String productName) {
    final bloc = context.read<RfqBloc>();

    final product = bloc.state.subCategories.firstWhere(
      (item) => item.id.toString() == productId,
    );

    _productController.text = productName;

    _productFocusNode.unfocus();

    setState(() {
      _selectedProductId = productId;

      _selectedProductDescription = product.description;
      _selectedProductUnit = product.unit;
      _showProductSuggestions = false;
    });

    bloc.add(ProductSelected(product));
  }

  void _addItem() {
    final productId = _selectedProductId;
    final productName = _productController.text.trim();
    final quantity = _quantityController.text.trim();

    if (productId == null || productName.isEmpty) {
      _showMessage('Please select a product');
      return;
    }

    if (quantity.isEmpty) {
      _showMessage('Please enter quantity');
      return;
    }

    final quantityValue = int.tryParse(quantity);

    if (quantityValue == null || quantityValue <= 0) {
      _showMessage('Please enter a valid quantity');
      return;
    }

    final available =
        context.read<RfqBloc>().state.selectedProduct?.availableQuantity ?? 0;
    if (available <= 0) {
      _showMessage('Out of stock');
      return;
    }
    if (quantityValue > available) {
      final unit = _selectedProductUnit?.trim() ?? '';
      _showMessage(
        unit.isEmpty
            ? 'Only $available available'
            : 'Only $available $unit available',
      );
      return;
    }

    context.read<RfqBloc>().add(AddRfqItem(quantity));

    setState(() {
      _selectedProductId = null;
      _productController.clear();
      _quantityController.clear();
      _selectedProductDescription = null;
      _selectedProductUnit = null;
      _selectedCategoryId = null;
      _categoryController.clear();
      _showProductSuggestions = false;
    });
  }

  void _showMessage(String message) {
    AppToast.error(context, message);
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String hintText,
    required IconData icon,
    bool selected = false,
  }) {
    final theme = context.appTheme;

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(14)),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: context.sp(13),
        color: theme.textSecondary.withValues(alpha: 0.7),
      ),
      prefixIcon: Icon(
        icon,
        size: context.sp(20),
        color: selected ? theme.success : theme.textSecondary,
      ),
      suffixIcon: selected
          ? Icon(
              Icons.check_circle_rounded,
              size: context.sp(20),
              color: theme.success,
            )
          : null,
      filled: true,
      fillColor: theme.white,
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.8),
      ),
      border: border(theme.border),
      enabledBorder: border(selected ? theme.success : theme.border),
      disabledBorder: border(theme.border.withValues(alpha: 0.6)),
      focusedBorder: border(theme.navy, width: 1.5),
    );
  }

  Widget _label(BuildContext context, String text, {bool required = false}) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.only(left: context.wp(1), bottom: context.hp(0.8)),
      child: RichText(
        text: TextSpan(
          text: text.toUpperCase(),
          style: TextStyle(
            fontSize: context.sp(11),
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: theme.textSecondary,
          ),
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: theme.error),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detailsCard(BuildContext context, RfqState state) {
    final theme = context.appTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(20)),
        border: Border.all(color: theme.border, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(context.wp(4)),
            child: Row(
              children: [
                Container(
                  width: context.wp(10.5),
                  height: context.wp(10.5),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                  child: Icon(
                    Icons.request_quote_outlined,
                    size: context.sp(21),
                    color: theme.navy,
                  ),
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RFQ Details',
                        style: TextStyle(
                          fontSize: context.sp(15.5),
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                      SizedBox(height: context.hp(0.2)),
                      Text(
                        'Choose a category, product and quantity',
                        style: TextStyle(
                          fontSize: context.sp(11.5),
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 0.5, thickness: 0.5, color: theme.border),
          Padding(
            padding: EdgeInsets.all(context.wp(4)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCategoryField(context, state),
                SizedBox(height: context.hp(2)),
                _buildProductField(context, state),
                SizedBox(height: context.hp(2)),
                _buildQuantityField(context),
                SizedBox(height: context.hp(2.4)),
                _buildAddButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: theme.background,
        appBar: AppBar(
          backgroundColor: theme.white,
          surfaceTintColor: theme.white,
          elevation: 0,
          shape: Border(bottom: BorderSide(color: theme.border, width: 0.8)),
          leading: Padding(
            padding: EdgeInsets.all(context.radius(10)),
            child: const AppBackButton(),
          ),
          centerTitle: true,
          title: Text(
            'Request for Quotation',
            style: TextStyle(
              fontSize: context.sp(18),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: context.wp(3)),
              child: Builder(
                builder: (context) {
                  return InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      context.push(AppRoutes.rfqHistory);
                    },
                    child: Container(
                      padding: EdgeInsets.all(context.wp(2)),
                      decoration: BoxDecoration(
                        color: theme.navy.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        size: context.sp(20),
                        color: theme.navy,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: const RfqSubmitButton(),
        body: BlocListener<RfqBloc, RfqState>(
          listenWhen: (previous, current) =>
              previous.submitSuccess != current.submitSuccess ||
              previous.errorMessage != current.errorMessage,
          listener: (context, state) {
            if (state.submitSuccess) {
              _notesController.clear();
              AppToast.success(context, state.successMessage);

              context.push(AppRoutes.rfqHistory);
            }

            if (state.errorMessage.isNotEmpty) {
              AppToast.error(context, state.errorMessage);
            }
          },
          child: BlocBuilder<RfqBloc, RfqState>(
            builder: (context, state) {
              return SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    context.wp(4),
                    context.hp(1.8),
                    context.wp(4),
                    context.hp(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.hasOpenQuotation) ...[
                        const OpenRfqBanner(),
                        SizedBox(height: context.hp(2)),
                      ],
                      _detailsCard(context, state),
                      if (state.addedItems.isNotEmpty) ...[
                        SizedBox(height: context.hp(2)),
                        buildAddedItemsCard(context, state),
                      ],
                      SizedBox(height: context.hp(2)),
                      buildNotesCard(context, controller: _notesController),
                      SizedBox(height: context.hp(2)),
                      buildAddressCard(context),
                      SizedBox(height: context.hp(2)),
                      buildDocumentCard(context),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryField(BuildContext context, RfqState state) {
    final categories = state.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, 'Category', required: true),
        TextField(
          controller: _categoryController,
          focusNode: _categoryFocusNode,
          style: TextStyle(
            fontSize: context.sp(14),
            color: context.appTheme.textPrimary,
          ),
          onChanged: (value) {
            setState(() {
              _showCategorySuggestions = true;
            });

            context.read<RfqBloc>().add(SearchRfqCategories(value));
          },
          decoration: _decoration(
            context,
            hintText: 'Search category',
            icon: Icons.category_outlined,
            selected: _selectedCategoryId != null,
          ),
        ),
        if (_showCategorySuggestions) ...[
          SizedBox(height: context.hp(0.7)),
          buildSuggestionContainer(
            context,
            child: state.categoriesLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : categories.isEmpty
                ? emptySuggestion(context, 'No categories found')
                : SizedBox(
                    height: context.hp(30),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: context.appTheme.border),
                      itemBuilder: (context, index) {
                        final category = categories[index];

                        return InkWell(
                          onTap: () {
                            _selectCategory(
                              category.id.toString(),
                              category.name.toString(),
                            );
                          },
                          child: buildSuggestionItem(
                            context,
                            imageUrl: category.image,
                            name: category.name.toString(),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductField(BuildContext context, RfqState state) {
    final theme = context.appTheme;
    final enabled = _selectedCategoryId != null;

    final products = state.subCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, 'Product', required: true),
        TextField(
          controller: _productController,
          focusNode: _productFocusNode,
          enabled: enabled,
          style: TextStyle(fontSize: context.sp(14), color: theme.textPrimary),
          onChanged: (value) {
            if (!enabled) return;

            setState(() {
              _showProductSuggestions = true;
            });

            context.read<RfqBloc>().add(SearchRfqProducts(value));
          },
          decoration: _decoration(
            context,
            hintText: enabled ? 'Search product' : 'Select category first',
            icon: Icons.inventory_2_outlined,
            selected: _selectedProductId != null,
          ).copyWith(
            fillColor: enabled
                ? theme.white
                : theme.border.withValues(alpha: 0.3),
          ),
        ),
        if (_showProductSuggestions && enabled) ...[
          SizedBox(height: context.hp(0.7)),
          buildSuggestionContainer(
            context,
            child: state.subCategoriesLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : products.isEmpty
                ? emptySuggestion(context, 'No products found')
                : SizedBox(
                    height: context.hp(30),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: products.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: theme.border),
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return InkWell(
                          onTap: () {
                            _selectProduct(
                              product.id.toString(),
                              product.name.toString(),
                            );
                          },
                          child: buildSuggestionItem(
                            context,
                            imageUrl: product.thumbnail,
                            name: product.name.toString(),
                            price: product.displayPrice,
                            mrp: product.mrp,
                            availability: product.availabilityLabel,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
        if (state.selectedProduct != null) ...[
          SizedBox(height: context.hp(0.8)),
          Text(
            state.selectedProduct!.availabilityLabel,
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w700,
              color: state.selectedProduct!.availableQuantity <= 0
                  ? theme.error
                  : theme.textSecondary,
            ),
          ),
        ],
        if (state.selectedProduct != null &&
            (state.selectedProduct!.displayPrice > 0 ||
                state.selectedProduct!.mrp > 0)) ...[
          SizedBox(height: context.hp(1)),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: context.wp(2),
            children: [
              if (state.selectedProduct!.displayPrice > 0)
                Text(
                  '₹${state.selectedProduct!.displayPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w800,
                    color: theme.primary,
                  ),
                ),
              if (state.selectedProduct!.mrp > 0 &&
                  state.selectedProduct!.mrp !=
                      state.selectedProduct!.displayPrice)
                Text(
                  'MRP ₹${state.selectedProduct!.mrp.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                    decoration: state.selectedProduct!.mrp >
                            state.selectedProduct!.displayPrice
                        ? TextDecoration.lineThrough
                        : null,
                    color: theme.textSecondary,
                  ),
                ),
            ],
          ),
        ],
        if (_selectedProductId != null &&
            _selectedProductDescription != null &&
            _selectedProductDescription!.isNotEmpty) ...[
          SizedBox(height: context.hp(1.6)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.wp(3.2)),
            decoration: BoxDecoration(
              color: theme.navy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(context.radius(12)),
              border: Border.all(color: theme.navy.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: context.hp(0.1)),
                  child: Icon(
                    Icons.info_outline_rounded,
                    size: context.sp(16),
                    color: theme.navy,
                  ),
                ),
                SizedBox(width: context.wp(2)),
                Expanded(
                  child: Text(
                    _selectedProductDescription!,
                    style: TextStyle(
                      fontSize: context.sp(12.5),
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: theme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuantityField(BuildContext context) {
    final theme = context.appTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, 'Quantity', required: true),
        TextField(
          controller: _quantityController,
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: context.sp(14), color: theme.textPrimary),
          onChanged: (value) {
            context.read<RfqBloc>().add(QuantityChanged(value));
          },
          decoration: _decoration(
            context,
            hintText: 'Enter quantity',
            icon: Icons.numbers_outlined,
          ).copyWith(
            suffixText: _selectedProductUnit,
            suffixStyle: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w800,
              color: theme.navy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    final theme = context.appTheme;

    return SizedBox(
      width: double.infinity,
      height: context.hp(6),
      child: ElevatedButton.icon(
        onPressed: _addItem,
        icon: Icon(Icons.add_rounded, size: context.sp(22)),
        label: Text(
          'Add Item',
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.navy,
          foregroundColor: theme.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
          ),
        ),
      ),
    );
  }
}