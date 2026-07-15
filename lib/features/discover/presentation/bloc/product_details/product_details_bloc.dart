import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductDetailsBloc
    extends Bloc<ProductDetailsEvent, ProductDetailsState> {
  final ProductDetailsRepository repository;

  ProductDetailsBloc(this.repository)
      : super(const ProductDetailsState()) {
    on<ProductDetailsLoaded>(_onLoaded);
    on<ProductQuantityChanged>(_onQuantityChanged);
    on<ProductImageChanged>(_onImageChanged);
    on<ProductTabChanged>(_onTabChanged);
  }

  Future<void> _onLoaded(
    ProductDetailsLoaded event,
    Emitter<ProductDetailsState> emit,
  ) async {
    emit(
      state.copyWith(
        loading: true,
        errorMessage: null,
      ),
    );

    try {
      final product = await repository.getProductDetails(
        event.productName,
      );

      emit(
        state.copyWith(
          loading: false,
          product: product.data,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          loading: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onQuantityChanged(
    ProductQuantityChanged event,
    Emitter<ProductDetailsState> emit,
  ) {
    emit(
      state.copyWith(
        quantity: event.quantity,
      ),
    );
  }

  void _onImageChanged(
    ProductImageChanged event,
    Emitter<ProductDetailsState> emit,
  ) {
    emit(
      state.copyWith(
        selectedImage: event.index,
      ),
    );
  }

  void _onTabChanged(
    ProductTabChanged event,
    Emitter<ProductDetailsState> emit,
  ) {
    emit(
      state.copyWith(
        selectedTab: event.index,
      ),
    );
  }
}