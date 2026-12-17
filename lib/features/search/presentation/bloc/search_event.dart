import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchInitialLoaded extends SearchEvent {
  const SearchInitialLoaded();
}

class SearchProductsRequested extends SearchEvent {
  final String query;

  const SearchProductsRequested(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearchHistoryRequested extends SearchEvent {
  const ClearSearchHistoryRequested();
}

class SearchResultsLoadMore extends SearchEvent {
  const SearchResultsLoadMore();
}
