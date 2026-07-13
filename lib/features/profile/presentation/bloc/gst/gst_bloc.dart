import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_event.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_state.dart';

class GstBloc extends Bloc<GstEvent, GstState> {
  final GstRepository repository;

  GstBloc(this.repository) : super(const GstState()) {
    on<GstInitialLoaded>(_onInitialLoaded);
  }

  Future<void> _onInitialLoaded(
    GstInitialLoaded event,
    Emitter<GstState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final profile = await repository.getGstProfile();

    final documents = await repository.getDocuments();

    emit(
      state.copyWith(isLoading: false, profile: profile, documents: documents),
    );
  }
}
