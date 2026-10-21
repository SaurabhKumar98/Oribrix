// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/features/splash/domain/repository/splash_video_repository.dart';
// import 'package:housizy/features/splash/presentation/bloc/splash_video_event.dart';
// import 'package:housizy/features/splash/presentation/bloc/splash_video_state.dart';

// class SplashVideoBloc extends Bloc<SplashVideoEvent, SplashVideoState> {
//   final SplashVideoRepository repository;

//   SplashVideoBloc(this.repository) : super(const SplashVideoState()) {
//     on<LoadSplashVideo>(_loadVideo);
//   }

//   Future<void> _loadVideo(
//     LoadSplashVideo event,
//     Emitter<SplashVideoState> emit,
//   ) async {
//     emit(state.copyWith(loading: true, clearError: true));

//     try {
//       final response = await repository.getSplashVideo();

//       emit(state.copyWith(loading: false, video: response.data));
//     } catch (e) {
//       emit(state.copyWith(loading: false, errorMessage: e.toString()));
//     }
//   }
// }
