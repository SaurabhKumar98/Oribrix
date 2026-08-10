//   import 'package:flutter/material.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
// import 'package:housizy/features/profile/presentation/widgets/rfq/section_title.dart';

// Widget buildCategoryField(BuildContext context, RfqState state) {
//     final search = _categoryController.text.trim().toLowerCase();

//     final categories = state.categories.where((category) {
//       return category.name.toString().toLowerCase().contains(search);
//     }).toList();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,

//       children: [
//         sectionTitle(context, 'Category', required: true),

//         SizedBox(height: context.hp(0.8)),

//         TextField(
//           controller: _categoryController,
//           focusNode: _categoryFocusNode,

//           onChanged: (_) {
//             setState(() {
//               _showCategorySuggestions = true;
//             });
//           },

//           decoration: _inputDecoration(
//             context,
//             hintText: 'Search category',
//             icon: Icons.category_outlined,
//             selected: _selectedCategoryId != null,
//           ),
//         ),

//         if (_showCategorySuggestions) ...[
//           SizedBox(height: context.hp(0.7)),

//           _buildSuggestionContainer(
//             context,

//             child: state.categoriesLoading
//                 ? const Center(
//                     child: Padding(
//                       padding: EdgeInsets.all(24),
//                       child: CircularProgressIndicator(),
//                     ),
//                   )
//                 : categories.isEmpty
//                 ? _emptySuggestion(context, 'No categories found')
//                 : ListView.separated(
//                     padding: EdgeInsets.zero,

//                     shrinkWrap: false,

//                     physics: const BouncingScrollPhysics(),

//                     itemCount: categories.length,

//                     separatorBuilder: (_, __) =>
//                         Divider(height: 1, color: context.appTheme.border),

//                     itemBuilder: (context, index) {
//                       final category = categories[index];

//                       return InkWell(
//                         onTap: () {
//                           _selectCategory(
//                             category.id.toString(),
//                             category.name.toString(),
//                           );
//                         },

//                         child: _buildSuggestionItem(
//                           context,

//                           imageUrl: category.image,

//                           name: category.name.toString(),
//                         ),
//                       );
//                     },
//                   ),
//           ),
//         ],
//       ],
//     );
//   }
