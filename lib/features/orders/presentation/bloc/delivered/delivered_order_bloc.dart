import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/orders/domain/models/delivered/ratings_submit_model.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';

class DeliveredOrderBloc
    extends Bloc<DeliveredOrderEvent, DeliveredOrderState> {
  final DeliveredOrderRepository repository;

  DeliveredOrderBloc(this.repository) : super(const DeliveredOrderState()) {
    on<DeliveredOrderLoaded>(_onDeliveredOrderLoaded);
    on<DeliveredRatingChanged>(_onRatingChanged);
    on<DeliveredCommentChanged>(_onCommentChanged);
    on<SubmitProductRatings>(_onSubmitProductRatings);
  }

  Future<void> _onDeliveredOrderLoaded(
    DeliveredOrderLoaded event,
    Emitter<DeliveredOrderState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final response = await repository.getDeliveredOrder(
        orderId: event.orderId,
      );

      final order = response.data;

      final ratings = <String, int>{};
      final comments = <String, String>{};

      if (order != null) {
        for (final item in order.items) {
          ratings[item.vendorProductId] = item.rating;
          comments[item.vendorProductId] = item.comment;
        }
      }

      emit(
        state.copyWith(
          loading: false,
          order: order,
          ratings: ratings,
          comments: comments,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, errorMessage: e.toString()));
    }
  }

  void _onRatingChanged(
    DeliveredRatingChanged event,
    Emitter<DeliveredOrderState> emit,
  ) {
    final updatedRatings = Map<String, int>.from(state.ratings);

    updatedRatings[event.vendorProductId] = event.rating;

    emit(state.copyWith(ratings: updatedRatings));
  }

  void _onCommentChanged(
    DeliveredCommentChanged event,
    Emitter<DeliveredOrderState> emit,
  ) {
    final updatedComments = Map<String, String>.from(state.comments);

    updatedComments[event.vendorProductId] = event.comment;

    emit(state.copyWith(comments: updatedComments));
  }

  Future<void> _onSubmitProductRatings(
    SubmitProductRatings event,
    Emitter<DeliveredOrderState> emit,
  ) async {
    final order = state.order;

    if (order == null) {
      return;
    }

    for (final item in order.items) {
      final rating = state.ratings[item.vendorProductId] ?? 0;

      if (rating == 0) {
        emit(
          state.copyWith(
            errorMessage: 'Please rate all products before submitting.',
          ),
        );
        return;
      }
    }

    final request = RatingSubmitModel(
      ratings: order.items.map((item) {
        return RatingItemModel(
          vendorProductId: item.vendorProductId,
          rating: state.ratings[item.vendorProductId] ?? 0,
          comment: state.comments[item.vendorProductId] ?? '',
        );
      }).toList(),
    );

    emit(
      state.copyWith(
        isSubmitting: true,
        isSubmitSuccess: false,
        clearError: true,
      ),
    );

    try {
      await repository.submitRatings(request: request, orderId: event.orderId);

      emit(state.copyWith(isSubmitting: false, isSubmitSuccess: true));
    } catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.toString()));
    }
  }
}
