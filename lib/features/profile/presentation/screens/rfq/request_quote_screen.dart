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
import 'package:housizy/features/profile/presentation/widgets/rfq/build_needby_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_suggestion_container.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_suggestion_item.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/empty_suggestion.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/input_decoration.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/rfq_submit_button.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

class RfqScreen extends StatelessWidget {
  const RfqScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RfqBloc>(
          create: (_) {
            return sl<RfqBloc>()..add(const LoadRfqCategories());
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,

      appBar: AppBar(
        backgroundColor: context.appTheme.white,
        surfaceTintColor: context.appTheme.white,
        elevation: 0,

        leading: Padding(
          padding: EdgeInsets.all(context.radius(10)),
          child: const AppBackButton(),
        ),
        centerTitle: true,

        title: Text(
          'Request for Quotation',
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w700,
            color: context.appTheme.textPrimary,
          ),
        ),
        actions: [
          Builder(
            builder: (context) {
              return IconButton(
                padding: EdgeInsets.only(right: context.wp(5)),
                icon: const Icon(Icons.history),
                onPressed: () {
                  context.push(AppRoutes.rfqHistory);
                },
              );
            },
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

                    buildNeedByCard(context, state),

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
    );
  }

  Widget _buildCategoryField(BuildContext context, RfqState state) {
    final categories = state.categories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(context, 'Category', required: true),

        SizedBox(height: context.hp(0.8)),

        TextField(
          controller: _categoryController,
          focusNode: _categoryFocusNode,

          onChanged: (value) {
            setState(() {
              _showCategorySuggestions = true;
            });

            context.read<RfqBloc>().add(SearchRfqCategories(value));
          },

          decoration: inputDecoration(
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
    final enabled = _selectedCategoryId != null;

    final products = state.subCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionTitle(context, 'Product', required: true),

        SizedBox(height: context.hp(0.8)),

        TextField(
          controller: _productController,
          focusNode: _productFocusNode,
          enabled: enabled,

          onChanged: (value) {
            if (!enabled) return;

            setState(() {
              _showProductSuggestions = true;
            });

            context.read<RfqBloc>().add(SearchRfqProducts(value));
          },

          decoration: inputDecoration(
            context,
            hintText: enabled ? 'Search product' : 'Select category first',
            icon: Icons.inventory_2_outlined,
            selected: _selectedProductId != null,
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
          ),
        ],

        if (_selectedProductId != null &&
            _selectedProductDescription != null &&
            _selectedProductDescription!.isNotEmpty) ...[
          SizedBox(height: context.hp(2)),

          sectionTitle(context, 'Description', required: false),
          SizedBox(height: context.hp(0.8)),

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.wp(3)),
            decoration: BoxDecoration(
              color: context.appTheme.white,
              borderRadius: BorderRadius.circular(context.radius(12)),
              border: Border.all(color: context.appTheme.border),
            ),
            child: Text(
              _selectedProductDescription!,
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.w500,
                color: context.appTheme.black,
              ),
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

          decoration:
              inputDecoration(
                context,
                hintText: 'Enter quantity',
                icon: Icons.numbers_outlined,
              ).copyWith(
                suffixText: _selectedProductUnit,
                suffixStyle: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.primary,
                ),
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
}
