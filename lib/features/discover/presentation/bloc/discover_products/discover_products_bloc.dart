import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';

class DiscoverProductsBloc
    extends Bloc<DiscoverProductsEvent, DiscoverProductsState> {
  final DiscoverProductsRepository repository;

  DiscoverProductsBloc(this.repository) : super(const DiscoverProductsState()) {
    on<DiscoverProductsLoaded>(_onLoaded);
  }

  Future<void> _onLoaded(
    DiscoverProductsLoaded event,
    Emitter<DiscoverProductsState> emit,
  ) async {
    emit(state.copyWith(loading: true));

    final products = await repository.getProducts(event.category);

    emit(state.copyWith(loading: false, products: products));
  }
}
