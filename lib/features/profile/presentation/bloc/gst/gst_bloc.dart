import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_event.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_state.dart';

class GstBloc extends Bloc<GstEvent, GstState> {
  final GstRepository repository;

  GstBloc(this.repository) : super(const GstState()) {
    on<GstInitialLoaded>(_onInitialLoaded);
    on<AddGstDetails>(_onAddGstDetails);
  }

  Future<void> _onInitialLoaded(
    GstInitialLoaded event,
    Emitter<GstState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, errorMessage: ''));

    try {
      final response = await repository.getGstProfile();

      emit(
        state.copyWith(
          isLoading: false,
          gstProfile: response.data,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onAddGstDetails(
    AddGstDetails event,
    Emitter<GstState> emit,
  ) async {
    emit(state.copyWith(isGSTAdding: true, errorMessage: '', isSuccess: false));

    try {
      final formData = FormData.fromMap({
        'legalName': event.legalName,
        'gstin': event.gstin,
        'pan': event.pan,
        'billingState': event.state,
        'billingAddress': event.billingAddress,

        if (event.gstDocument.isNotEmpty)
          'gstCertificate': await MultipartFile.fromFile(
            event.gstDocument,
            filename: File(event.gstDocument).path.split('/').last,
          ),

        if (event.panDocument.isNotEmpty)
          'panCard': await MultipartFile.fromFile(
            event.panDocument,
            filename: File(event.panDocument).path.split('/').last,
          ),

        if (event.tradeDocument != null)
          'tradeLicense': await MultipartFile.fromFile(
            event.tradeDocument!,
            filename: File(event.tradeDocument!).path.split('/').last,
          ),
      });

      final response = await repository.addGSTDetails(formData: formData);

      emit(
        state.copyWith(
          isGSTAdding: false,
          isSuccess: response.success,
          gstProfile: response.data,
          errorMessage: '',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isGSTAdding: false,
          isSuccess: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
