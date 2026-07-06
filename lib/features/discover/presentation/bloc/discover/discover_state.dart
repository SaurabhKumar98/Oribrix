import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_category_model.dart';

class DiscoverState extends Equatable {
  final bool isLoading;
  final List<DiscoverCategoryModel> categories;
  final int selectedIndex;
  final String searchQuery;

  const DiscoverState({
    this.isLoading = false,
    this.categories = const [],
    this.selectedIndex = 0,
    this.searchQuery = '',
  });

  DiscoverCategoryModel? get selectedCategory {
    if (categories.isEmpty) {
      return null;
    }

    return categories[selectedIndex];
  }

  DiscoverState copyWith({
    bool? isLoading,
    List<DiscoverCategoryModel>? categories,
    int? selectedIndex,
    String? searchQuery,
  }) {
    return DiscoverState(
      isLoading: isLoading ?? this.isLoading,
      categories: categories ?? this.categories,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    categories,
    selectedIndex,
    searchQuery,
  ];
}
