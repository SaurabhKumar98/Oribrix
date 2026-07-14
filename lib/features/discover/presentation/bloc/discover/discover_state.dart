import 'package:equatable/equatable.dart';
import 'package:housizy/features/discover/domain/models/discover/discover_response_model.dart';

enum DiscoverStatus { initial, loading, success, failure }

enum DiscoverSearchStatus { idle, searching }

class DiscoverState extends Equatable {
  final DiscoverStatus status;
  final String? errorMessage;
  final DiscoverSearchStatus searchStatus;
  final List<DiscoverCategoryModel> categories;
  final int selectedIndex;
  final String searchQuery;

  const DiscoverState({
    this.status = DiscoverStatus.initial,
    this.searchStatus = DiscoverSearchStatus.idle,
    this.errorMessage,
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
    DiscoverStatus? status,
    DiscoverSearchStatus? searchStatus,
    String? errorMessage,
    List<DiscoverCategoryModel>? categories,
    int? selectedIndex,
    String? searchQuery,
  }) {
    return DiscoverState(
      status: status ?? this.status,
      searchStatus: searchStatus ?? this.searchStatus,
      errorMessage: errorMessage ?? this.errorMessage,
      categories: categories ?? this.categories,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    selectedIndex,
    searchQuery,
    status,
    errorMessage,
  ];
}
