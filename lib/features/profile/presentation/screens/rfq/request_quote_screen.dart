import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/logger.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_added_items_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_suggestion_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

class RfqScreen extends StatelessWidget {
  const RfqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        return sl<RfqBloc>()..add(const LoadRfqCategories());
      },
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

  final FocusNode _categoryFocusNode = FocusNode();

  final FocusNode _productFocusNode = FocusNode();

  bool _showCategorySuggestions = false;
  bool _showProductSuggestions = false;

  String? _selectedCategoryId;
  String? _selectedProductId;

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

    _categoryFocusNode.dispose();
    _productFocusNode.dispose();

    super.dispose();
  }

  void _selectCategory(String categoryId, String categoryName) {
    AppLogger.info(
      'UI: Category selected | '
      'id=$categoryId | '
      'name=$categoryName',
    );

    _categoryController.text = categoryName;

    _categoryFocusNode.unfocus();

    setState(() {
      _selectedCategoryId = categoryId;
      _selectedProductId = null;

      _productController.clear();
      _quantityController.clear();

      _showCategorySuggestions = false;
      _showProductSuggestions = false;
    });

    context.read<RfqBloc>().add(CategorySelected(categoryId));
  }

  void _selectProduct(String productId, String productName) {
    AppLogger.info(
      'UI: Product selected | '
      'id=$productId | '
      'name=$productName',
    );

    final bloc = context.read<RfqBloc>();

    final product = bloc.state.subCategories.firstWhere(
      (item) => item.id.toString() == productId,
    );

    _productController.text = productName;

    _productFocusNode.unfocus();

    setState(() {
      _selectedProductId = productId;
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

    AppLogger.info(
      'UI: Adding RFQ item | '
      'productId=$productId | '
      'product=$productName | '
      'quantity=$quantity',
    );

    context.read<RfqBloc>().add(AddRfqItem(quantity));

    setState(() {
      _selectedProductId = null;
      _productController.clear();
      _quantityController.clear();
      _showProductSuggestions = false;
    });
  }

  void _showMessage(String message) {
    AppToast.error(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,

      appBar: AppBar(
        backgroundColor: context.appTheme.background,
        elevation: 0,

        leading: Padding(
          padding: EdgeInsets.all(context.radius(10)),
          child: const AppBackButton(),
        ),

        title: Text(
          'Request for Quotation',
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
      ),

      body: BlocBuilder<RfqBloc, RfqState>(
        builder: (context, state) {
          return SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),

              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1),
                context.wp(5),
                context.hp(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  buildSectionCard(
                    context,
                    icon: Icons.request_quote_outlined,
                    title: 'RFQ Details',

                    child: Column(
                      children: [
                        _buildCategoryField(context, state),

                        SizedBox(height: context.hp(2)),

                        _buildProductField(context, state),

                        SizedBox(height: context.hp(2)),

                        _buildQuantityField(context),

                        SizedBox(height: context.hp(2)),

                        _buildAddButton(context),
                      ],
                    ),
                  ),

                  if (state.addedItems.isNotEmpty) ...[
                    SizedBox(height: context.hp(2)),

                    buildAddedItemsCard(context, state),
                  ],

                  SizedBox(height: context.hp(2)),

                  _buildAddressCard(context),

                  SizedBox(height: context.hp(2)),

                  _buildDocumentCard(context),
                ],
              ),
            ),
          );
        },
      ),

      bottomNavigationBar: BlocBuilder<RfqBloc, RfqState>(
        builder: (context, state) {
          return SafeArea(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                context.wp(5),
                context.hp(1.2),
                context.wp(5),
                context.hp(1.2),
              ),

              decoration: BoxDecoration(
                color: context.appTheme.background,

                border: Border(top: BorderSide(color: context.appTheme.border)),
              ),

              child: SizedBox(
                height: context.hp(6.5),
                width: double.infinity,

                child: ElevatedButton(
                  onPressed: state.addedItems.isEmpty || state.loading
                      ? null
                      : () {
                          context.read<RfqBloc>().add(const SubmitRfqPressed());
                        },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.appTheme.primary,

                    foregroundColor: context.appTheme.white,

                    disabledBackgroundColor: context.appTheme.border,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(40)),
                    ),
                  ),

                  child: state.loading
                      ? SizedBox(
                          height: context.wp(5),
                          width: context.wp(5),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Submit RFQ',
                          style: TextStyle(
                            fontSize: context.sp(16),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryField(BuildContext context, RfqState state) {
    final search = _categoryController.text.trim().toLowerCase();

    final categories = state.categories.where((category) {
      return category.name.toString().toLowerCase().contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(context, 'Category', required: true),

        SizedBox(height: context.hp(0.8)),

        TextField(
          controller: _categoryController,
          focusNode: _categoryFocusNode,

          onChanged: (_) {
            setState(() {
              _showCategorySuggestions = true;
            });
          },

          decoration: _inputDecoration(
            context,
            hintText: 'Search category',
            icon: Icons.category_outlined,
            selected: _selectedCategoryId != null,
          ),
        ),

        if (_showCategorySuggestions) ...[
          SizedBox(height: context.hp(0.7)),

          _buildSuggestionContainer(
            context,

            child: state.categoriesLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : categories.isEmpty
                ? _emptySuggestion(context, 'No categories found')
                : ListView.separated(
                    padding: EdgeInsets.zero,

                    shrinkWrap: false,

                    physics: const BouncingScrollPhysics(),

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
        ],
      ],
    );
  }

  Widget _buildProductField(BuildContext context, RfqState state) {
    final enabled = _selectedCategoryId != null;

    final search = _productController.text.trim().toLowerCase();

    final products = state.subCategories.where((product) {
      return product.name.toString().toLowerCase().contains(search);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(context, 'Product', required: true),

        SizedBox(height: context.hp(0.8)),

        TextField(
          controller: _productController,
          focusNode: _productFocusNode,

          enabled: enabled,

          onChanged: (_) {
            if (!enabled) return;

            setState(() {
              _showProductSuggestions = true;
            });
          },

          decoration: _inputDecoration(
            context,
            hintText: enabled ? 'Search product' : 'Select category first',
            icon: Icons.inventory_2_outlined,
            selected: _selectedProductId != null,
          ),
        ),

        if (_showProductSuggestions && enabled) ...[
          SizedBox(height: context.hp(0.7)),

          _buildSuggestionContainer(
            context,

            child: state.subCategoriesLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : products.isEmpty
                ? _emptySuggestion(context, 'No products found')
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    primary: false,
                    shrinkWrap: false,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: context.appTheme.border),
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
                        ),
                      );
                    },
                  ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuantityField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        sectionTitle(context, 'Quantity', required: true),

        SizedBox(height: context.hp(0.8)),

        TextField(
          controller: _quantityController,

          keyboardType: TextInputType.number,

          onChanged: (value) {
            context.read<RfqBloc>().add(QuantityChanged(value));
          },

          decoration: _inputDecoration(
            context,
            hintText: 'Enter quantity',
            icon: Icons.numbers_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: context.hp(6),

      child: ElevatedButton.icon(
        onPressed: _addItem,

        icon: const Icon(Icons.add),

        label: Text(
          'Add Item',
          style: TextStyle(
            fontSize: context.sp(15),
            fontWeight: FontWeight.w700,
          ),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: context.appTheme.primary,

          foregroundColor: context.appTheme.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radius(14)),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context) {
    return buildSectionCard(
      context,

      icon: Icons.location_on_outlined,

      title: 'Delivery Address',

      child: Container(
        width: double.infinity,

        padding: EdgeInsets.all(context.wp(4)),

        decoration: BoxDecoration(
          color: context.appTheme.background,

          borderRadius: BorderRadius.circular(context.radius(16)),

          border: Border.all(color: context.appTheme.border),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Icon(Icons.location_on, color: context.appTheme.primary),

            SizedBox(width: context.wp(3)),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Site B-12',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: context.hp(0.5)),

                  Text(
                    'Whitefield · 560066',
                    style: TextStyle(
                      fontSize: context.sp(13),
                      color: context.appTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              size: context.sp(15),
              color: context.appTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard(BuildContext context) {
    return buildSectionCard(
      context,

      icon: Icons.description_outlined,

      title: 'Document',

      child: InkWell(
        onTap: () {},

        borderRadius: BorderRadius.circular(context.radius(16)),

        child: Container(
          width: double.infinity,

          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.8),
          ),

          decoration: BoxDecoration(
            color: context.appTheme.background,

            borderRadius: BorderRadius.circular(context.radius(16)),

            border: Border.all(color: context.appTheme.border),
          ),

          child: Row(
            children: [
              Container(
                height: context.wp(11),
                width: context.wp(11),

                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: 0.08),

                  borderRadius: BorderRadius.circular(context.radius(10)),
                ),

                child: Icon(
                  Icons.upload_file_outlined,
                  color: context.appTheme.primary,
                ),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Attach Document',

                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: context.hp(0.4)),

                    Text(
                      'Optional • PDF, JPG or PNG',

                      style: TextStyle(
                        fontSize: context.sp(11),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: context.sp(15),
                color: context.appTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionContainer(
    BuildContext context, {
    required Widget child,
  }) {
    return Container(
      height: context.hp(30),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(14)),
        border: Border.all(color: context.appTheme.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hintText,
    required IconData icon,
    bool selected = false,
  }) {
    return InputDecoration(
      hintText: hintText,

      // Normal icon, NOT IMAGE
      prefixIcon: Icon(icon, color: context.appTheme.textSecondary),

      suffixIcon: selected
          ? Icon(Icons.check_circle, color: context.appTheme.primary)
          : null,

      filled: true,

      fillColor: context.appTheme.background,

      contentPadding: EdgeInsets.symmetric(
        horizontal: context.wp(4),
        vertical: context.hp(1.8),
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(14)),

        borderSide: BorderSide(color: context.appTheme.border),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(14)),

        borderSide: BorderSide(color: context.appTheme.border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.radius(14)),

        borderSide: BorderSide(color: context.appTheme.primary, width: 1.5),
      ),
    );
  }

  Widget _emptySuggestion(BuildContext context, String text) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.wp(5)),

        child: Text(
          text,

          style: TextStyle(
            color: context.appTheme.textSecondary,

            fontSize: context.sp(13),
          ),
        ),
      ),
    );
  }
}
