import 'package:equatable/equatable.dart';

class LogoutState extends Equatable {
  final bool loading;
  final String successMessage;
  final String? errorMessage;

  const LogoutState({
    this.loading = false,
    this.successMessage = '',
    this.errorMessage = null,
  });

  LogoutState copyWith({bool? loading, String? success, String? error}) {
    return LogoutState(
      loading: loading ?? this.loading,
      successMessage: success ?? this.successMessage,
      errorMessage: error ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [loading, successMessage, errorMessage];
}
