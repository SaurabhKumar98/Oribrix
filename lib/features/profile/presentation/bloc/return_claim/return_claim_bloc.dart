import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_event.dart';
import 'package:housizy/features/profile/presentation/bloc/return_claim/return_claim_state.dart';

class ReturnClaimBloc extends Bloc<ReturnClaimEvent, ReturnClaimState> {
  final ReturnClaimRepository repository;

  final String orderId;
  final String itemId;
  final String vendorProductId;
  final String productId;
  final int maxQuantity;

  final ImagePicker _imagePicker = ImagePicker();

  ReturnClaimBloc(
    this.repository, {
    required this.orderId,
    required this.itemId,
    required this.vendorProductId,
    this.productId = '',
    required this.maxQuantity,
  }) : super(ReturnClaimState(returnQuantity: maxQuantity)) {
    on<ClaimTypeChanged>(_onClaimTypeChanged);
    on<DescriptionChanged>(_onDescriptionChanged);
    on<ReturnQuantityChanged>(_onReturnQuantityChanged);

    on<AddEvidenceImagePressed>(_onAddEvidenceImage);
    on<RemoveEvidenceImage>(_onRemoveEvidenceImage);

    on<SubmitClaimPressed>(_onSubmit);

    on<ReturnHistoryRequested>(_onReturnHistoryRequested);
  }

  void _onClaimTypeChanged(
    ClaimTypeChanged event,
    Emitter<ReturnClaimState> emit,
  ) {
    emit(state.copyWith(selectedClaimType: event.claimType, clearError: true));
  }

  void _onDescriptionChanged(
    DescriptionChanged event,
    Emitter<ReturnClaimState> emit,
  ) {
    emit(state.copyWith(description: event.description, clearError: true));
  }

  void _onReturnQuantityChanged(
    ReturnQuantityChanged event,
    Emitter<ReturnClaimState> emit,
  ) {
    final quantity = event.quantity.clamp(1, maxQuantity);

    emit(state.copyWith(returnQuantity: quantity, clearError: true));
  }

  Future<void> _onAddEvidenceImage(
    AddEvidenceImagePressed event,
    Emitter<ReturnClaimState> emit,
  ) async {
    if (state.selectedImages.length >= 3) {
      emit(state.copyWith(errorMessage: 'You can select maximum 3 photos.'));
      return;
    }

    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: event.source, // camera or gallery, chosen in the bottom sheet
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (pickedImage == null) {
        return;
      }

      final file = File(pickedImage.path);

      final images = List<File>.from(state.selectedImages)..add(file);

      emit(state.copyWith(selectedImages: images, clearError: true));
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: event.source == ImageSource.camera
              ? 'Unable to open camera. Please check camera permission.'
              : 'Unable to open gallery. Please check photo permission.',
        ),
      );
    }
  }

  void _onRemoveEvidenceImage(
    RemoveEvidenceImage event,
    Emitter<ReturnClaimState> emit,
  ) {
    final images = List<File>.from(state.selectedImages);

    if (event.index < 0 || event.index >= images.length) {
      return;
    }

    images.removeAt(event.index);

    emit(state.copyWith(selectedImages: images, clearError: true));
  }

  Future<void> _onSubmit(
    SubmitClaimPressed event,
    Emitter<ReturnClaimState> emit,
  ) async {
    if (state.selectedClaimType.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Please select an issue type.'));
      return;
    }

    if (state.returnQuantity <= 0) {
      emit(
        state.copyWith(errorMessage: 'Please select a valid return quantity.'),
      );
      return;
    }

    if (state.returnQuantity > maxQuantity) {
      emit(
        state.copyWith(
          errorMessage:
              'Return quantity cannot be greater than ordered quantity.',
        ),
      );
      return;
    }

   
    if (state.selectedImages.isEmpty) {
      emit(state.copyWith(errorMessage: 'Please upload at least one photo.'));
      return;
    }

    try {
      emit(
        state.copyWith(
          isSubmitting: true,
          isSubmitted: false,
          clearError: true,
        ),
      );

      final formData = FormData.fromMap({
        'orderId': orderId,
        'itemId': itemId,
        if (productId.trim().isNotEmpty) 'productId': productId.trim(),
        if (vendorProductId.trim().isNotEmpty)
          'vendorProductId': vendorProductId.trim(),
        'returnQuantity': state.returnQuantity,
        'reason': state.selectedClaimType,
        'comments': state.description.trim(),
      });

      for (final image in state.selectedImages) {
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(
              image.path,
              filename: image.path.split(Platform.pathSeparator).last,
            ),
          ),
        );
      }

      await repository.submitClaim(orderId: orderId, data: formData);

      emit(
        state.copyWith(
          isSubmitting: false,
          isSubmitted: true,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          isSubmitted: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onReturnHistoryRequested(
    ReturnHistoryRequested event,
    Emitter<ReturnClaimState> emit,
  ) async {
    try {
      emit(state.copyWith(isHistoryLoading: true, historyErrorMessage: ''));

      final history = await repository.getReturnHistory();

      emit(
        state.copyWith(
          returnHistory: history.data.data,
          isHistoryLoading: false,
          historyErrorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isHistoryLoading: false,
          historyErrorMessage: e.toString(),
        ),
      );
    }
  }
}